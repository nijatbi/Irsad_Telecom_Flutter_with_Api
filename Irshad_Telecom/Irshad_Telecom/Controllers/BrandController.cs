using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.BrandDto;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Cryptography;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class BrandController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly IWebHostEnvironment _web;
        public BrandController(AppDBContext context, IWebHostEnvironment web)
        {
            _context = context;
            _web = web;
        }

        [HttpPost]
        public IActionResult Create([FromForm]BrandCreateDto createDto)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            
            if (!createDto.formFile.ContentType.Contains("image/"))
            {
                return BadRequest("Please only image");
            }
            var existBrand=_context.Brands.Any(p=>!p.isDeleted && p.Name.ToLower()==createDto.Name.ToLower());
            if (existBrand)
            {
                return BadRequest("This brand is exist");
            }
            Brand newBrand = new();
            
            newBrand.Name = createDto.Name;
            if (createDto.formFile.Length / 1024 > 5000)
            {
                return BadRequest("Image size is bigger 5MB");
            }
            var newUrl = Guid.NewGuid().ToString() + createDto.formFile.FileName;
            var path = Path.Combine(_web.WebRootPath, "brand", newUrl);
            using (FileStream file = new FileStream(path, FileMode.Create))
            {
                createDto.formFile.CopyTo(file);
            }
            newBrand.ImageUrl = newUrl;
            _context.Brands.Add(newBrand);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK); 
        }
        [Authorize(Roles = "Admin")]
        [HttpPut("Update/{id}")]
        public IActionResult Update(int? id,[FromForm]UpdateBrandDto updateBrandDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            if (!updateBrandDto.formFile.ContentType.Contains("image/"))
            {
                return BadRequest("Please only image");
            }
            var existBrand=_context.Brands.FirstOrDefault(p=>p.isDeleted==false && p.Id==id);
            if(existBrand==null) { return BadRequest("Brand not found"); }

            var existBrandwithName = _context.Brands.Any(p => !p.isDeleted && p.Name.ToLower() == updateBrandDto.Name.ToLower() && p.Id!=id);
            if (existBrandwithName)
            {
                return BadRequest("This brand is exist");
            }
            if (updateBrandDto.formFile.Length / 1024 > 5000)
            {
                return BadRequest("Image size is bigger 5MB");
            }
            var newUrl = Guid.NewGuid().ToString() + updateBrandDto.formFile.FileName;
            var path = Path.Combine(_web.WebRootPath, "brand", newUrl);
            using (FileStream file = new FileStream(path, FileMode.Create))
            {
                updateBrandDto.formFile.CopyTo(file);
            }
            existBrand.ImageUrl = newUrl;
            existBrand.Name = updateBrandDto.Name;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }

        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var brands = _context.Brands.Include(p=>p.Products).OrderByDescending(p=>p.Id ).ToList();
            var returnBrand = brands.Select(p => new BrandReturnDto()
            {
                Name = p.Name,
                ImageUrl = p.ImageUrl,
                Id = p.Id,
                ProductCount=p.Products.Count,
                CreatedAt=p.CreatedTime,
                isDeleted=p.isDeleted,
                UpdatedAt=p.UpdatedTime,
                DeletedTime=p.DeletedTime,
            });
            return Ok(returnBrand);
        }
        [Authorize(Roles = "Admin,SuperAdmin,Member")]
        [HttpGet("{id}")]
        public IActionResult GetById(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existBrand = _context.Brands.Include(p=>p.Products).FirstOrDefault(p =>p.Id == id);
            if (existBrand == null) return BadRequest("Brand not found");
            BrandReturnDto returnBrand = new()
            {
                Name = existBrand.Name,
                ImageUrl = existBrand.ImageUrl,
                Id = existBrand.Id,
                CreatedAt=existBrand.CreatedTime,
                ProductCount=existBrand.Products.Count,
                isDeleted=existBrand.isDeleted,
                UpdatedAt=existBrand.UpdatedTime,

                DeletedTime=existBrand.DeletedTime,
            };
            return Ok(returnBrand);
        }
        [HttpPost("SearchBrand/{search}")]
        public IActionResult SearchBrand(string? search)
        {
            var brands = _context.Brands.ToList();
            var returnBrand = brands.Select(p => new BrandReturnDto()
            {
                Name = p.Name,
                ImageUrl = p.ImageUrl,
                Id = p.Id,
                CreatedAt = p.CreatedTime,
                isDeleted = p.isDeleted
            });
            if (search == null || search=="")
            {
                return Ok(returnBrand);
            }
            else
            {
                return Ok(returnBrand.Where(p=>p.Name.ToLower().Contains(search.ToLower())));
            }
        }

        [Authorize(Roles = "Admin")]
        [HttpDelete("{id}")]
        public IActionResult Delete(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existBrand = _context.Brands.FirstOrDefault(p => !p.isDeleted && p.Id == id);
            if (existBrand == null) return BadRequest("Brand not found");
            existBrand.DeletedTime=DateTime.Now; 
            existBrand.isDeleted=true;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [Authorize(Roles = "Admin")]

        [HttpGet("getPagination/{skip}/{take}")]
        public IActionResult PaginationPage(int skip=1,int take = 4)
        {
            var brands = _context.Brands.ToList();
            var returnBrands = brands.Select(p => new BrandReturnDto()
            {
                Name = p.Name,
                Id= p.Id,
                ImageUrl = p.ImageUrl,
                isDeleted = p.isDeleted,
                CreatedAt = p.CreatedTime
            }).OrderBy(p=>p.CreatedAt).Skip((skip-1)*take).Take(take).ToList();
            return Ok(new { size = brands.Count, returnBrands });


        }
    }
}
