using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.MobileBasket;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Twilio.Rest.Trunking.V1;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class MobileBasketController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly UserManager<AppUser> _userManager;
        private readonly RoleManager<IdentityRole> _roleManager;
        private readonly SignInManager<AppUser> _signInManager;
        public MobileBasketController(AppDBContext context, UserManager<AppUser> userManager, RoleManager<IdentityRole> roleManager, SignInManager<AppUser> signInManager)
        {
            _context = context;
            _userManager = userManager;
            _roleManager = roleManager;
            _signInManager = signInManager;
        }
        [HttpPost("AddProductToBasket")]
        public IActionResult AddProduct([FromForm]MobileBasketAdded basketAdded)
        {
            if(basketAdded.ProductId==null) { return BadRequest("Id not found"); }
            var existProduct = _context.Products.Include(p => p.Images).Include(p => p.Comments)
              .Include(p => p.Category).Include(p => p.Brand).Include(p => p.Features).OrderByDescending(p => p.Id).FirstOrDefault(p => p.Id == basketAdded.ProductId);
            if (existProduct == null) return BadRequest("Product  not found");
            var existBasket = _context.MobileBaskets
                .Include(p => p.Products).FirstOrDefault(p => p.Email == basketAdded.EmailAdress || (p.IpAdres == basketAdded.IpAdres && p.IpAdres != null));
            MobileBasketProduct newProduct = new()
            {
                isBasket = false,
                Count = 1,
                ProductId = basketAdded.ProductId,
            };
            if (existBasket == null)
            {
                MobileBasket newMobilBasket = new MobileBasket()
                {
                    Email = basketAdded.EmailAdress != null ? basketAdded.EmailAdress : null,
                    IpAdres = basketAdded.IpAdres != null ? basketAdded.IpAdres : null,
                };
               newProduct.MobileBasketId=newMobilBasket.Id;
                newMobilBasket.Products.Add(newProduct);
                _context.MobileBaskets.Add(newMobilBasket);
            }
            else
            {
                newProduct.MobileBasketId = existBasket.Id;
                existBasket.Products.Add(newProduct);
            }
            existBasket.Products.Add(newProduct);
            _context.MobileBasketProducts.Add(newProduct);
            _context.SaveChanges();
            return Ok();
        }
        [HttpPost("increment")]
        public IActionResult IncrementCount([FromForm] MobileBasketAdded basketAdded)
        {
            if (basketAdded.ProductId == null) { return BadRequest("Id not found"); }
            var existBasket = _context.MobileBaskets
                .Include(p => p.Products).FirstOrDefault(p => p.Email == basketAdded.EmailAdress || (p.IpAdres == basketAdded.IpAdres && p.IpAdres != null));
            if(existBasket==null) { return BadRequest("Basket not found"); }
            var existProductInBasket=existBasket.Products.FirstOrDefault(p=>p.ProductId==basketAdded.ProductId);   
            if(existProductInBasket==null) { return BadRequest("Basketin icinde bele bir mehsul yoxudr"); }
            existProductInBasket.Count++;
            _context.SaveChanges();
            return Ok();
        }
        [HttpPost("decrement")]
        public IActionResult Decrement([FromForm] MobileBasketAdded basketAdded)
        {
            if (basketAdded.ProductId == null) { return BadRequest("Id not found"); }
            var existBasket = _context.MobileBaskets
                .Include(p => p.Products).FirstOrDefault(p => p.Email == basketAdded.EmailAdress || (p.IpAdres == basketAdded.IpAdres && p.IpAdres != null));
            if (existBasket == null) { return BadRequest("Basket not found"); }
            var existProductInBasket = existBasket.Products.FirstOrDefault(p => p.ProductId == basketAdded.ProductId);
            if (existProductInBasket == null) { return BadRequest("Basketin icinde bele bir mehsul yoxudr"); }
            if (existProductInBasket.Count == 1) {
                existBasket.Products.Remove(existProductInBasket);
            }
            else
            {
                existProductInBasket.Count--;
            }
            _context.SaveChanges();
            return Ok();
        }
        [HttpDelete]
        public IActionResult DeleteProduct([FromForm] MobileBasketAdded basketAdded)
        {
            if (basketAdded.ProductId == null) { return BadRequest("Id not found"); }
            var existBasket = _context.MobileBaskets
                .Include(p => p.Products).FirstOrDefault(p => p.Email == basketAdded.EmailAdress || (p.IpAdres == basketAdded.IpAdres && p.IpAdres != null));
            if (existBasket == null) { return BadRequest("Basket not found"); }
            var existProductInBasket = existBasket.Products.FirstOrDefault(p => p.ProductId == basketAdded.ProductId);
            if (existProductInBasket == null) { return BadRequest("Basketin icinde bele bir mehsul yoxudr"); }
            existBasket.Products.Remove(existProductInBasket);
            _context.SaveChanges();
            return Ok();
        }
        [HttpPost("getAllProductWithIp")]            
        public IActionResult GetWithIp([FromForm] string? ipAdress)
        {
            var existMobileBasket = _context.MobileBaskets.Include(p => p.Products).ThenInclude(x => x.Product).ThenInclude(x => x.Category)
                .Include(p => p.Products).ThenInclude(p => p.Product).ThenInclude(p => p.Images)
                .FirstOrDefault(p => p.IpAdres == ipAdress);
            if(existMobileBasket==null)
            {
                MobileBasket mobileBasket = new()
                {
                    IpAdres = ipAdress,
                    Email = null,
                    Products = null
                };
                _context.MobileBaskets.Add(mobileBasket);
                _context.SaveChanges();
                return Ok(new ReturnMobileBasket()
                {
                    Email = null,
                    Ip = mobileBasket.IpAdres,
                    Products=null
                });
            }
            else
            {
                var returnBasket = new ReturnMobileBasket()
                {
                    Ip = existMobileBasket.IpAdres,

                };
                returnBasket.Products = existMobileBasket.Products.Select(p => new ReturnBasketProduct()
                {
                    CategoryName = p.Product.Category.Name,
                    Name = p.Product.Name,
                    Price = p.Product.Price,
                    PricePercent = p.Product.PricePercent==null ? null : p.Product.PricePercent,
                    Id = p.Product.Id,
                    Count = p.Count,
                    Description = p.Product.Description,
                    ImageUrl = p.Product.Images[0].ImageUrl,
                }).ToList();
                return Ok(returnBasket);
            }
        }

        [HttpPost("getallWithEMail")]
        public IActionResult GetWithIpWitEmail([FromForm] string? email)
        {
            var existMobileBasket = _context.MobileBaskets.Include(p => p.Products).ThenInclude(x => x.Product).ThenInclude(x => x.Category)
                .Include(p => p.Products).ThenInclude(p => p.Product).ThenInclude(p => p.Images)
                .FirstOrDefault(p => p.Email == email);
            if (existMobileBasket == null)
            {
                MobileBasket mobileBasket = new()
                {
                    IpAdres = null,
                    Email = email,
                    Products = null
                };
                _context.MobileBaskets.Add(mobileBasket);
                _context.SaveChanges();
                return Ok(new ReturnMobileBasket()
                {
                    Email = email,
                    Ip = null,
                    Products = null
                });
            }
            else
            {
                var returnBasket = new ReturnMobileBasket()
                {
                    Ip = null,
                    Email=email

                };
                returnBasket.Products = existMobileBasket.Products.Select(p => new ReturnBasketProduct()
                {
                    CategoryName = p.Product.Category.Name,
                    Name = p.Product.Name,
                    Price = p.Product.Price,
                    PricePercent = p.Product.PricePercent == null ? null : p.Product.PricePercent,
                    Id = p.Product.Id,
                    Count = p.Count,
                    Description = p.Product.Description,
                    ImageUrl = p.Product.Images[0].ImageUrl,
                }).ToList();
                return Ok(returnBasket);
            }
        }
    }
}
