using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.AnswerDtos;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AnswerController : ControllerBase
    {
        private readonly AppDBContext _context;

        public AnswerController(AppDBContext context)
        {
            _context = context;
        }
        [Authorize(Roles ="Admin")]
        [HttpPost("Create")]
        public IActionResult Create([FromForm]CreateAnswerdto createDto)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            var existHeader = _context.AnswerHeaders.FirstOrDefault(p => p.Id == createDto.AnswerHeaderId);
            if (existHeader == null) return BadRequest("Header not found");
            Answer answer = new Answer()
            {
                Title = createDto.Title,
                Description = createDto.Description,
                AnswerHeaderId = createDto.AnswerHeaderId,
                AnswerHeader = existHeader
            };
            _context.Answers.Add(answer);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var answers=_context.Answers.OrderByDescending(p=>p.Id).Include(p=>p.AnswerHeader).ToList();
            var returnanswer = answers.Select(p => new ReturnAnswerDto()
            {
                Title = p.Title,
                isDeleted = p.isDeleted,
                CreatedTime = p.CreatedTime,
                HeaderName=p.AnswerHeader.Name,
                Id = p.Id,
                Description = p.Description,
            });
            return Ok(returnanswer);
        }
        [HttpDelete("{id}")]
        public IActionResult Delete(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existAnswer=_context.Answers.FirstOrDefault(p=>p.Id==id);
            if (existAnswer == null) return BadRequest("Not found");
            existAnswer.isDeleted = true;
            existAnswer.DeletedTime=DateTime.Now;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }

        [HttpGet("GetAnswerWithStatusCode/{statusCode}/{num}")]
        public IActionResult GetStatusCode(int? statusCode,int num)
        {
            if (statusCode == null) return BadRequest("Not found");
            var result = _context.AnswerHeaders.FirstOrDefault(p => p.Id== statusCode) != null ? 
                _context.Answers.Include(p=>p.AnswerHeader).Where(p => p.AnswerHeader.Id == statusCode && p.isDeleted==false).ToList().Take(num*3)
                : statusCode == 0? 
                _context.Answers.Include(p => p.AnswerHeader).Where(p => p.isDeleted == false).ToList().Take(num * 3) : 
                _context.Answers.Include(p => p.AnswerHeader).Where(p => p.isDeleted == false).ToList().Take(num * 3);
            var returnAnswer = result.Select(p=>new ReturnAnswerDto()
            {
                Title = p.Title,
                isDeleted = p.isDeleted,
                CreatedTime = p.CreatedTime,
                HeaderName = p.AnswerHeader.Name,
                Id = p.Id,
                Description = p.Description,
            });
            return Ok(returnAnswer);

        }
        [HttpGet("GetHeader")]
        public IActionResult GetHeader()
        {
            var existHeader = _context.AnswerHeaders.ToList();
            return Ok(existHeader);
        }
        [HttpGet("Search/{search}")]
        public IActionResult Search(string? search)
        {
            var existAnswer = _context.Answers.Include(p => p.AnswerHeader).Where(p => p.Title.ToLower().Contains(search.ToLower()));
            var returnanswer = existAnswer.Select(p => new ReturnAnswerDto()
            {
                Title = p.Title,
                isDeleted = p.isDeleted,
                CreatedTime = p.CreatedTime,
                HeaderName = p.AnswerHeader.Name,
                Id = p.Id,
                Description = p.Description,
            });
            return Ok(returnanswer);
        }
        [HttpGet("GetBydId/{id}")]
        public IActionResult GetId(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existAnswer=_context.Answers.Include(p=>p.AnswerHeader).FirstOrDefault(p=>p.Id == id);
            if (existAnswer == null) return BadRequest("Answer not found");
            return Ok(new ReturnAnswerDto()
            {
                Title = existAnswer.Title,
                Description = existAnswer.Description,
                Id = existAnswer.Id,
                CreatedTime = existAnswer.CreatedTime,
                isDeleted = existAnswer.isDeleted,
                HeaderName= existAnswer.AnswerHeader.Name,  
            });
        }
        [Authorize(Roles ="Admin")]
        [HttpPut("Update")]
        public IActionResult Update([FromForm]UpdateAnswerDto updateAnswerDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existAnswer=_context.Answers.Include(p=>p.AnswerHeader).FirstOrDefault(p=>p.Id==updateAnswerDto.id);
            if (existAnswer == null) return BadRequest("Answer not found");
            existAnswer.Title=updateAnswerDto.title;
            existAnswer.Description=updateAnswerDto.description;
            existAnswer.UpdatedTime = DateTime.Now;
            existAnswer.AnswerHeaderId=updateAnswerDto.answerHeaderId;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
    }
}
