using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.VideoBlogDto;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class VideoBlogController : ControllerBase
    {
        private readonly AppDBContext _context;

        public VideoBlogController(AppDBContext context)
        {
            _context = context;
        }
        [HttpPost("Create")]
        public IActionResult Create([FromForm]CreateVideoBlogDto createVideoBlogDto)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            VideoBlog newVideoBlog = new()
            {
                Title = createVideoBlogDto.Title,
                Description = createVideoBlogDto.Description == null ? null : createVideoBlogDto.Description,
                YoUtubeUrl = createVideoBlogDto.YoUtubeUrl,
                isYoutube=createVideoBlogDto.isYoutube
            };
            _context.VideoBlogs.Add(newVideoBlog);
            _context.SaveChanges();
            return Ok();
        }
        [HttpGet("GetAll")]
        public IActionResult GetALL()
        {
            var videoBlogs = _context.VideoBlogs.ToList();
            return Ok(videoBlogs.Select(p => new ReturnVideoBlogDto()
            {
                Id=p.Id,
                Title = p.Title,
                Description = p.Description,
                isYoutube = p.isYoutube,
                YoUtubeUrl = p.YoUtubeUrl,
                CreatedTime= Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),

            }).ToList());
        }
        [HttpGet("filter/{statusCode}")]
        public IActionResult FilterVideo(int statusCode)
        {
            var videoBlogs = _context.VideoBlogs.OrderByDescending(p => p.CreatedTime).ToList();
            var returnBlogs = videoBlogs.Select(p => new ReturnVideoBlogDto()
            {
                Title = p.Title,
                Description = p.Description,
                Id=p.Id,
                isYoutube = p.isYoutube,
                YoUtubeUrl = p.YoUtubeUrl,
                CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),

            }).ToList();
            var result = statusCode == 1 ? returnBlogs.OrderByDescending(p=>p.CreatedTime).Where(p=>p.isYoutube==false).Take(3).ToList()
                :statusCode== 2 ? returnBlogs.OrderByDescending(p => p.CreatedTime).Where(p=>p.isYoutube==true).Take(3).ToList() : returnBlogs;

            return Ok(result);

        }
    }
}
