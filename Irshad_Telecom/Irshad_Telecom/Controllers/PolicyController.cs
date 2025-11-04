using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.PolicyDtos;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Infrastructure;
using Microsoft.EntityFrameworkCore;
using System.Globalization;
using System.Text;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class PolicyController : ControllerBase
    {
        private  readonly AppDBContext _dbContext;

        public PolicyController(AppDBContext dbContext)
        {
            _dbContext = dbContext;
        }
        [Authorize(Roles = "Admin,SupperAdmin")]

        [HttpPost("Create")]
        public IActionResult Create([FromForm]CreatePolicyDto createPolicyDto)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            Policy newPolicy = new()
            {
                Key = createPolicyDto.Key,
                Value = createPolicyDto.Value
            };
            _dbContext.Policies.Add(newPolicy);
            _dbContext.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var policies=_dbContext.Policies.OrderByDescending(p=>p.Id).ToList();
            var result = policies.Select(p => new ReturnPolicyDto()
            {
                Id=p.Id,
                IsDeleted=p.isDeleted,
                Key = p.Key,
                Datetime= Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
            Value = p.Value
            });

            return Ok(result);
        }
        [HttpGet("{id}")]
        public IActionResult Get(int? id) {
            if (id == null) return BadRequest("Id not found");
            var existPolicy=_dbContext.Policies.FirstOrDefault(p=>p.Id==id);
            if (existPolicy == null) return BadRequest("Policy not found");
            var result = new ReturnPolicyDto()
            {
                Id = existPolicy.Id,
                Key = existPolicy.Key,
                UpdatedTime=existPolicy.UpdatedTime!=null ? existPolicy.UpdatedTime.Value.ToString().Split(" ")[0] : null,
                DeletedTime=existPolicy.DeletedTime==null ? null : existPolicy.DeletedTime.Value.ToString().Split(" ")[0],
                Datetime = Convert.ToDateTime(existPolicy.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString().Split(" ")[0],
                IsDeleted = existPolicy.isDeleted,
                Value = existPolicy.Value
            };
            return Ok(result); 
        
        }
        [HttpPut("{id}")]
        public IActionResult Update(int?id , [FromForm]UpdatePolicyDto updatePolicyDto)
        {
            if (id == null) return BadRequest("Id not found");
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existPolicy= _dbContext.Policies.FirstOrDefault(p=>!p.isDeleted && p.Id==id);   
            if(existPolicy == null) return NotFound();
            existPolicy.Value = updatePolicyDto.Value;
            existPolicy.Key=updatePolicyDto.Key;
            _dbContext.SaveChanges();
            return Ok();
        }


        [Authorize(Roles ="Admin")]
        [HttpDelete("{id}")]
        public IActionResult DetelePolicy(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existPolicy = _dbContext.Policies.FirstOrDefault(p => p.Id == id);
            if(existPolicy == null) return NotFound();
            existPolicy.isDeleted = true;
            existPolicy.DeletedTime = Convert.ToDateTime(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            _dbContext.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }

       
    }
}
