using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.CategoryDto;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking.Internal;
using System.Diagnostics.Eventing.Reader;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class CategoryController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly IWebHostEnvironment _web;
        public CategoryController(AppDBContext context, IWebHostEnvironment web)
        {
            _context = context;
            _web = web;
        }
        [Authorize(Roles = "Admin")]
        [HttpPost("Create")]
        public IActionResult Create([FromForm] CreateCategoryDto createCategoryDto)
        {
            if (!ModelState.IsValid) return Ok(ModelState);
            Category newCategory = new();
            newCategory.Name = createCategoryDto.Name;

            var existCategorywithName = _context.Categories.Include(p => p.Parent).Any(p => p.Name.ToLower() == createCategoryDto.Name.ToLower());
            if (existCategorywithName)
            {
                return BadRequest("This category is exist");
            }
            if (createCategoryDto.IsMain == true)
            {
                newCategory.IsMain = true;
                newCategory.ParentId = null;
                newCategory.Parent = null;
                newCategory.IsChild = false;
                newCategory.ChildCategories = null;
                if (createCategoryDto.imageUrl == null)
                {
                    return BadRequest("Esas kateqoriyanin sekli olmalidir");
                }
                if (!createCategoryDto.imageUrl.ContentType.Contains("image"))
                {
                    return BadRequest("Please choose the image");
                }
                if (createCategoryDto.imageUrl.Length / 1024 > 5000)
                {
                    return BadRequest("Image is bigger 5NB");
                }

                var newUrl = Guid.NewGuid().ToString() + createCategoryDto.imageUrl.FileName;
                var path = Path.Combine(_web.WebRootPath, "category", newUrl);
                using (FileStream file = new FileStream(path, FileMode.Create))
                {
                    createCategoryDto.imageUrl.CopyTo(file);
                }
                newCategory.ImageUrl = newUrl;
            }
            else if (createCategoryDto.IsMain == false)
            {
                newCategory.IsMain = false;
                newCategory.ImageUrl = null;
                newCategory.ParentId = createCategoryDto.ParentId;
                if(createCategoryDto.ParentId==null) { return BadRequest("Choose the parent category"); }
                if (createCategoryDto.IsChild == true)
                {
                    newCategory.IsChild = true;
                    var existParent = _context.Categories.Include(p => p.ChildCategories).Include(p => p.Parent).FirstOrDefault(p => p.Id == createCategoryDto.ParentId);
                    if (existParent == null)
                    {
                        return Ok("Xeta bas verdi");
                    }
                    existParent.ChildCategories.Add(newCategory);
                }
                else
                {
                    newCategory.IsChild = false;
                }
            }
           

            _context.Categories.Add(newCategory);
            _context.SaveChanges();
            return Ok();
        }



        [HttpGet("{id}")]
        public IActionResult GetByid(int? id)
        {
            if (id == null) { return BadRequest("Id not found"); }
            var existCategory = _context.Categories.Include(p => p.Parent).Include(p => p.ChildCategories).FirstOrDefault(p => p.Id == id);
            if (existCategory == null) return BadRequest("Category not found");
            var returnCategory = new ReturnCategory()
            {
                Name = existCategory.Name,
                CreatedTime = Convert.ToDateTime(existCategory.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),

                ImageUrl = existCategory.ImageUrl == null ? null : existCategory.ImageUrl,
                IsMain = existCategory.IsMain,
                IsChild = existCategory.IsChild,
                Id=existCategory.Id,
                IsDeleted = existCategory.isDeleted,
                ParentId = existCategory.ParentId == null ? null : existCategory.ParentId,
                ParentName = existCategory.ParentId == null ? null : existCategory.Parent.Name,
            };
            if (existCategory.IsMain == false && existCategory.IsChild == false)
            {
                var returnChildCategory = existCategory.ChildCategories.Select(p => new ReturnChildCategory()
                {
                    Name = p.Name,
                    IsDeleted = p.isDeleted
                }).ToList();
                returnCategory.ChildCategory = returnChildCategory;

            }
            else
            {
                returnCategory.ChildCategory = null;
            }
            return Ok(returnCategory);

        }
        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var categories = _context.Categories.Include(p => p.Parent).OrderBy(p => p.Id).OrderByDescending(p=>p.Id).ToList();
            var returnCat = categories.Select(p => new ReturnCategory()
            {
                Name = p.Name,
                IsChild = p.IsChild,
                IsDeleted = p.isDeleted,
                Id=p.Id,
                ParentId = p.ParentId == null ? null : p.ParentId,
                ParentName = p.ParentId == null ? null : p.Parent.Name,
                IsMain = p.IsMain,
                CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                ImageUrl = p.ImageUrl,

            });
            return Ok(returnCat);
        }
        [Authorize(Roles ="Admin")]
        [HttpDelete("{id}")]
        public IActionResult Delete(int? id)
        {
            if (id == null) return BadRequest("Idnot found");
            var existCat=_context.Categories.FirstOrDefault(p=>p.Id==id);
            if (existCat == null) return BadRequest("Category not found");
            existCat.isDeleted = true;
            existCat.DeletedTime = DateTime.Now;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }

        [HttpPost("FilterCategory")]
        public IActionResult FilterCategory([FromForm]FilterCategory  filter)
        {
            if (!ModelState.IsValid) return BadRequest("Xeta");
            
            var category = _context.Categories.Where(p => p.isDeleted == false);
            if (filter.isMain)
            {
                var returnCat = category.Where(p => p.IsMain == true).Select(p => new ReturnCategory()
                {
                    Name = p.Name,
                    IsChild = p.IsChild,
                    IsDeleted = p.isDeleted,
                    Id = p.Id,
                    ParentId = p.ParentId == null ? null : p.ParentId,
                    ParentName = p.ParentId == null ? null : p.Parent.Name,
                    IsMain = p.IsMain,
                    CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                    ImageUrl = p.ImageUrl,
                });
                return Ok(returnCat);

            }
            else if(filter.isMain == false && filter.isChild == false)
            {
                var returnCat = category.Where(p => p.IsMain).Select(p => new ReturnCategory()
                {
                    Name = p.Name,
                    IsChild = p.IsChild,
                    IsDeleted = p.isDeleted,
                    Id = p.Id,
                    ParentId = p.ParentId == null ? null : p.ParentId,
                    ParentName = p.ParentId == null ? null : p.Parent.Name,
                    IsMain = p.IsMain,
                    CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                    ImageUrl = p.ImageUrl,
                });
                return Ok(returnCat);

            }
            else if(filter.isMain == false && filter.isChild == true)
            {
                var returnCat = category.Where(p => p.IsMain == false && p.IsChild == false).Select(p => new ReturnCategory()
                {
                    Name = p.Name,
                    IsChild = p.IsChild,
                    IsDeleted = p.isDeleted,
                    Id = p.Id,
                    ParentId = p.ParentId == null ? null : p.ParentId,
                    ParentName = p.ParentId == null ? null : p.Parent.Name,
                    IsMain = p.IsMain,
                    CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                    ImageUrl = p.ImageUrl,
                });
                return Ok(returnCat);
            }
            return Ok("ela");
        }

        [HttpGet("searchCategory/{search}")]
        public IActionResult Search(string? search)
        {
            var categories = _context.Categories.Include(p => p.ChildCategories).Include(p => p.Parent).Where(p => p.Name.ToLower().Contains(search.ToLower())).ToList();
            var returnCat = categories.Select(p => new ReturnCategory()
            {
                Name = p.Name,
                IsChild = p.IsChild,
                IsDeleted = p.isDeleted,
                Id = p.Id,
                ParentId = p.ParentId == null ? null : p.ParentId,
                ParentName = p.ParentId == null ? null : p.Parent.Name,
                IsMain = p.IsMain,
                CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                ImageUrl = p.ImageUrl,

            });
            return Ok(returnCat);
        }
    }
}
