using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.BlogDto;
using Irshad_Telecom.DTO.CategoryDto;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Data;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class BlogController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly IWebHostEnvironment _web;
        public BlogController(AppDBContext context, IWebHostEnvironment web)
        {
            _context = context;
            _web = web;
        }
        [Authorize(Roles = "Admin")]
        [HttpPost("Create")]
        public IActionResult Create([FromForm]BlogCreateDto blogCreateDto)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            Blog newBlog = new();
            newBlog.Title=blogCreateDto.Title;
            newBlog.Description=blogCreateDto.Description;
            if (!blogCreateDto.formFile.ContentType.Contains("image"))
            {
                return BadRequest("Please choose the image");
            }
            if (blogCreateDto.formFile.Length / 1024 > 5000)
            {
                return BadRequest("Image is bigger 5NB");
            }

            var newUrl = Guid.NewGuid().ToString() + blogCreateDto.formFile.FileName;
            var path = Path.Combine(_web.WebRootPath, "blog", newUrl);
            using (FileStream file = new FileStream(path, FileMode.Create))
            {
                blogCreateDto.formFile.CopyTo(file);
            }
            newBlog.ImageUrl = newUrl;
           
            _context.Blogs.Add(newBlog);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var blogs = _context.Blogs.OrderByDescending(p => p.Id).ToList();
            var returnblog = blogs.Select(p => new ReturnBlogDto()
            {
                Title = p.Title,
                Description = p.Description,
                ImageUrl = p.ImageUrl,
                Id = p.Id,
                Datetime= Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                isDeleted=p.isDeleted
            }).ToList();
            return Ok(returnblog);
        }

        [HttpGet("{id}")]
        public IActionResult GetById(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existBlog = _context.Blogs.FirstOrDefault(p => p.Id == id);
            if (existBlog == null) return BadRequest("Blog not found");
            return Ok(new ReturnBlogDto()
            {
                Id = existBlog.Id,
                Title = existBlog.Title,
                Description = existBlog.Description,
                ImageUrl = existBlog.ImageUrl,
                Datetime = Convert.ToDateTime(existBlog.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                isDeleted=existBlog.isDeleted
            });
        }
        [HttpGet("searchBlog/{search}")]
        public IActionResult Search(string? search)
        {
            var categories = _context.Blogs.Where(p => p.Title.ToLower().Contains(search.ToLower())).ToList();
            var returnCat = categories.Select(p => new ReturnBlogDto()
            {
               
                Datetime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                ImageUrl = p.ImageUrl,
                isDeleted=p.isDeleted,
                Id=p.Id,
                Title=p.Title,
                Description=p.Description,

            });
            return Ok(returnCat);
        }
        [Authorize(Roles ="Admin")]
        [HttpDelete("{id}")]
        public IActionResult Delete(int? id)
        {
            if (id == null) return BadRequest("Id notfound");
            var existBlog = _context.Blogs.FirstOrDefault(p => p.Id == id);
            if (existBlog == null) return BadRequest("Blog not found");
            existBlog.DeletedTime = DateTime.Now;
            existBlog.isDeleted = true;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }

        //[Authorize(Roles ="Admin")]
        [HttpPut]
        public IActionResult Update([FromForm]UpdateBlogDto updateBlogDto)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            var existBlog=_context.Blogs.FirstOrDefault(p=>p.Id== updateBlogDto.id);
            if (existBlog == null) return BadRequest("Blog not found");
            if(updateBlogDto.imageUrl==null)
            {
                existBlog.ImageUrl = existBlog.ImageUrl;
            }
            else
            {
                if (!updateBlogDto.imageUrl.ContentType.Contains("image"))
                {
                    return BadRequest("Please choose the image");
                }
                if (updateBlogDto.imageUrl.Length / 1024 > 5000)
                {
                    return BadRequest("Image is bigger 5NB");
                }
                var newUrl = Guid.NewGuid().ToString() + updateBlogDto.imageUrl.FileName;
                var path = Path.Combine(_web.WebRootPath, "blog", newUrl);
                using (FileStream file = new FileStream(path, FileMode.Create))
                {
                    updateBlogDto.imageUrl.CopyTo(file);
                }
                existBlog.ImageUrl=newUrl;
            }
            existBlog.Title = updateBlogDto.title;
            existBlog.Description=updateBlogDto.description;
            existBlog.UpdatedTime=DateTime.Now;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);

        }
    }
}
