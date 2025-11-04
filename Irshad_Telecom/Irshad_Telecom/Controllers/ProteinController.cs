using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.ProteinDtos;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Infrastructure;
using SixLabors.ImageSharp.PixelFormats;
using System.Collections.Immutable;
using Twilio.Rest.Trunking.V1;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ProteinController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly IWebHostEnvironment _web;

        public ProteinController(AppDBContext context, IWebHostEnvironment web)
        {
            _context = context;
            _web = web;
        }
        [HttpPost("create")]
        public IActionResult CreateItem([FromForm]CreateProteinDto proteinDto)
        {
           if(proteinDto.Name==null ) { return BadRequest("Ad bos qoyma"); }
            Proteinİtem newProtein = new()
            {
                Name = proteinDto.Name,
                CreatedTime = Convert.ToDateTime(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss")),
                IsDeleted = false,
                DeletedTime = null,
                Count = 1
               
           }; 

            if (proteinDto.FormFile == null)
            {
                newProtein.ImageUrl = null;
            }
            else
            {
                if (!proteinDto.FormFile.ContentType.Contains("image"))
                {
                    return BadRequest("Please only image");
                }
                if (proteinDto.FormFile.Length / 1024 > 5000)
                {
                    return BadRequest("Image size is bigger 5MB");
                }
                var newUrl = Guid.NewGuid().ToString() + proteinDto.FormFile.FileName;
                var path = Path.Combine(_web.WebRootPath, "proteins", newUrl);
                using (FileStream file = new FileStream(path, FileMode.Create))
                {
                    proteinDto.FormFile.CopyTo(file);
                }
                newProtein.ImageUrl = newUrl;
            }
           _context.Proteins.Add(newProtein);
           _context.SaveChanges();
           return Ok("Protein yaradildi");

        }

        [HttpGet("getall")]
        public  IActionResult GetAll()
        {
            var proteins=_context.Proteins.Where(p=>p.IsDeleted==false).OrderBy(p=>p.Name).ToList();
            var resultProtein = proteins.Select(p => new ReturnProteinDto()
            {
                Name = p.Name,
                Id = p.Id,
                CreatedTime = p.CreatedTime.ToString(),
                Count=p.Count,
                IsDeleted = p.IsDeleted,
                ImageUrl = p.ImageUrl == null ? null : p.ImageUrl
            }).ToList();
            if (proteins.Count > 0)
            {
                return Ok(resultProtein);
            }
            else
            {
                return NotFound();
            }
        }
        [HttpGet("getbyid")]
        public IActionResult getBYID(int? id)
        {
            if(id==null) return NotFound();
            var existProtein=_context.Proteins.FirstOrDefault(p=>p.IsDeleted==false && p.Id==id);   
            if(existProtein==null )return NotFound();
            return Ok(new ReturnProteinDto()
            {
                Name = existProtein.Name,
                ImageUrl = existProtein.ImageUrl == null ? null : existProtein.ImageUrl,
                CreatedTime = existProtein.CreatedTime.ToString(),
                IsDeleted = existProtein.IsDeleted,
                Count=existProtein.Count,
                Id = existProtein.Id
            });
        }
        [HttpDelete]
        public IActionResult Delete(int?id)
        {
            if (id == null) return NotFound();
            var existProtein = _context.Proteins.FirstOrDefault(p =>p.Id == id);
            if (existProtein == null) return NotFound();
            existProtein.IsDeleted = true;
            existProtein.DeletedTime = Convert.ToDateTime(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            _context.SaveChanges();
            return Ok();
        }

        [HttpPost("CreateUser")]
        public IActionResult CreateUser([FromForm]CreateProteinUser proteinDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existUser = _context.ProteinUsers.FirstOrDefault(p => p.EmailAdress == proteinDto.EmailAdress);
            if (existUser != null) return BadRequest("Bu emaille acilib");
            ProteinUser newUser = new()
            {
                EmailAdress = proteinDto.EmailAdress,
                Pasword = proteinDto.Pasword,
            };
            _context.ProteinUsers.Add(newUser);
            _context.SaveChanges();
            return Ok();
        }
        [HttpPost("loginUser")]
        public IActionResult LoginUSER([FromForm] CreateProteinUser userLogin)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var user=_context.ProteinUsers.FirstOrDefault(p=>p.EmailAdress==userLogin.EmailAdress);
            if (user == null) return BadRequest("User sehvdi");
            if (user.Pasword == userLogin.Pasword)
            {
                return Ok();
            }
            else
            {
                return BadRequest("Parol sehvdi");
            }

        }
    }
}
