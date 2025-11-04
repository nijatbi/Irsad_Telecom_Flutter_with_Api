using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.CityDtosd;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.ApiExplorer;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class CityController : ControllerBase
    {
        private readonly AppDBContext _context;

        public CityController(AppDBContext context)
        {
            _context = context;
        }
        [HttpPost("Create")]
        public IActionResult Create(string? name)
        {
            if(name == null) { return BadRequest("Zehmet olmasa adi daxil edin"); }
            var existCity=_context.Citys.FirstOrDefault(p=>!p.isDeleted && p.Name.ToLower()== name.ToLower());
            if (existCity != null) return BadRequest("Bele seher movcuddr");
            City city = new()
            {
                Name = name,
            };
            _context.Citys.Add(city);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("getall")]
        public IActionResult Getall()
        {
            var cities= _context.Citys.Where(p=>!p.isDeleted).ToList();
            var result = cities.Select(p => new ReturnCityDto()
            {
                Name = p.Name,
                Id = p.Id
            });
            return Ok(result);
        }
        
    }
}
