using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.KampaniyaDtos;
using Irshad_Telecom.DTO.ProductDtos;
using Irshad_Telecom.Entity;
using Irshad_Telecom.Migrations;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Runtime.InteropServices;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class KampaniyaController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly IWebHostEnvironment _web;

        public KampaniyaController(AppDBContext context, IWebHostEnvironment web)
        {
            _context = context;
            _web = web;
        }
        //[Authorize(Roles = "Admin")]

        [HttpPost("Create")]

        public  IActionResult Create([FromForm]CreateKampaniyaDto createKampaniyaDto)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            Kampaniya newKampaniya = new()
            {
                Title = createKampaniyaDto.Title,
                Description = createKampaniyaDto.Description,
                StartTime = Convert.ToDateTime(DateTime.Now.ToString("dddd, dd MMMM yyyy")),
                EndTime = Convert.ToDateTime(createKampaniyaDto.EndTime.ToString("dddd, dd MMMM yyyy"))
            };

            if (!createKampaniyaDto.formFile.ContentType.Contains("image/"))
            {
                return BadRequest("Zehmet olmasa jpg,png formatinda fayl secin");
            }
            if (createKampaniyaDto.formFile.Length / 1024 > 10000)
            {
                return BadRequest("10 mb dan boyuk sekildir");
            }
            if (createKampaniyaDto.EndTime < DateTime.Now)
            {
                return BadRequest("Zehmet olmasa bitme zamanini duzgun gosterin");
            }
            var newUrl = Guid.NewGuid().ToString() + createKampaniyaDto.formFile.FileName;
            var path = Path.Combine(_web.WebRootPath, "img", newUrl);
            using (FileStream file = new FileStream(path, FileMode.Create))
            {
                createKampaniyaDto.formFile.CopyTo(file);
            }
            newKampaniya.ImageUrl = newUrl;
            _context.Kampaniyas.Add(newKampaniya);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }

      

        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var kampaniyalar = _context.Kampaniyas.Include(p => p.Products).ThenInclude(p => p.Category)
                .Include(p => p.Products).ThenInclude(p => p.Brand)
                .Include(p => p.Products).ThenInclude(p => p.Images)
                .OrderByDescending(p => p.Id)
                .Select(p => new ReturnKampaniyaDto()
                {
                    Id = p.Id,
                    Title = p.Title,
                    Description = p.Description,
                    StartTime = p.StartTime,
                    EndTime = p.EndTime,
                    DeletedTime = p.DeletedTime,
                    isDeleted = p.isDeleted,
                    ImageUrl = p.ImageUrl,
                    Products = p.Products.Select(a => new ReturnProductDto() { Id = a.Id,
                        Name = a.Name,
                        Price = a.Price,
                        PricePercent = a.PricePercent,
                        BrandName=a.Brand.Name,
                        CategoryName=a.Category.Name,
                        Count=a.Count,
                        GoldPrice=a.GoldPrice,
                        ProductCode=a.ProductCode,
                        ImageUrl = a.Images.Select(image => new ReturnProductImageDto()
                        {
                            Id = image.Id,
                            ImageUrl = image.ImageUrl
                        }).ToList()
                    }).ToList()
                })
        .ToList(); 

    return Ok(kampaniyalar); 

        }
        [HttpGet("{id}")]
        public IActionResult GetbyId(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existKampaniya = _context.Kampaniyas.Include(p=>p.Products).ThenInclude(p=>p.Images)
                .Include(p=>p.Products).ThenInclude(p=>p.Category)
                .Include(p => p.Products).ThenInclude(p => p.Brand)
                .FirstOrDefault(p =>p.Id == id);
            if (existKampaniya == null) return BadRequest("Kampaniya notFound");
            var products=existKampaniya.Products;   
            var kampaniyaReturn = new ReturnKampaniyaDto()
            {
                Id=existKampaniya.Id,
                ImageUrl = existKampaniya.ImageUrl,
                Title = existKampaniya.Title,
                Products=products.Select(x=>new ReturnProductDto()
                {
                    Name= x.Name,
                    Description= x.Description,
                    Price=x.Price,
                    PricePercent=x.PricePercent,    
                    BrandName=x.Brand.Name,
                    CategoryName=x.Category.Name,
                    Count=x.Count,
                    ImageUrl = x.Images.Select(a=>new ReturnProductImageDto()
                    {
                        ImageUrl=a.ImageUrl
                    }).ToList(),
                    isDeleted=x.isDeleted,
                    ProductCode=x.ProductCode,
                    Id=x.Id,
                    
                }).ToList(),
               
                Description = existKampaniya.Description,
                DeletedTime=existKampaniya.DeletedTime==null ? null : existKampaniya.DeletedTime.Value,
                EndTime = existKampaniya.EndTime,
                isDeleted=existKampaniya.isDeleted,
                
                StartTime = existKampaniya.StartTime,
            };
            return Ok(kampaniyaReturn );

        }



        [Authorize(Roles = "Admin")]

        [HttpDelete("{id}")]
        public IActionResult Deleted(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existKamp=_context.Kampaniyas.FirstOrDefault(p=>!p.isDeleted && p.Id == id);
            if (existKamp == null) return BadRequest("Kampaniya not found");
            existKamp.isDeleted = true;
            existKamp.DeletedTime = Convert.ToDateTime(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            _context.SaveChanges();
            return Ok();
        }

        [Authorize(Roles = "Admin")]
        [HttpPost("search")]
        public IActionResult SearchKampaniya(string? search)
        {
            var kamps = _context.Kampaniyas.ToList();
            var returnKamp = kamps.Select(p => new ReturnKampaniyaDto()
            {
                Id = p.Id,
                Title = p.Title,
                Description = p.Description,
                StartTime = p.StartTime,
                EndTime = p.EndTime,
                DeletedTime = p.DeletedTime == null ? null : p.DeletedTime.Value,
                isDeleted = p.isDeleted,
                ImageUrl = p.ImageUrl
            });
            if (search == null || search == "")
            {
                return Ok(returnKamp);
            }
            else
            {
                return Ok(returnKamp.Where(p => p.Title.ToLower().Contains(search.ToLower())));
            }
        }
    }
}
