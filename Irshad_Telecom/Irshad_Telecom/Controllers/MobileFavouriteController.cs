using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.MobileFavourite;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Net;
using Twilio.Rest.Trunking.V1;
using Twilio.TwiML.Voice;
using static QRCoder.PayloadGenerator;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class MobileFavouriteController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly UserManager<AppUser> _userManager;
        private readonly RoleManager<IdentityRole> _roleManager;
        private readonly SignInManager<AppUser> _signInManager;
        private readonly IConfiguration _config;

        public MobileFavouriteController(AppDBContext context, UserManager<AppUser> userManager, RoleManager<IdentityRole> roleManager, SignInManager<AppUser> signInManager, IConfiguration config)
        {
            _context = context;
            _userManager = userManager;
            _roleManager = roleManager;
            _signInManager = signInManager;
            _config = config;
        }
        [HttpPost("addFavourite")]
        public IActionResult AddFAVorite([FromForm]MobileFavouriteAdded favouriteAdded)
        {
            if (favouriteAdded.ProductId == null)
            {
                return BadRequest("id not found");
            }
            var existProduct=_context.Products.Include(p=>p.Images).Include(p=>p.Comments)
                .Include(p=>p.Category).Include(p=>p.Brand).Include(p=>p.Features).OrderByDescending(p=>p.Id).FirstOrDefault(p=>p.Id==favouriteAdded.ProductId);
            if (existProduct == null) return BadRequest("Product  not found");
            var existMobileFavourite = _context.MobileFavourites
                .Include(p=>p.Products).FirstOrDefault(p => p.EmailAddres == favouriteAdded.EmailAdress || (p.IpAddress == favouriteAdded.IpAdres && p.IpAddress!=null));

          
            if (existMobileFavourite == null)
            {
                

                MobileFavourite newMobileFavourite = new()
                {
                    CreatedTime = DateTime.UtcNow,
                    EmailAddres = favouriteAdded.EmailAdress != null ? favouriteAdded.EmailAdress : null,
                    IpAddress = favouriteAdded.IpAdres != null ? favouriteAdded.IpAdres : null,
                   
                };
                MobileFavouriteProduct favouriteProduct = new()
                {
                    ProductId = favouriteAdded.ProductId,
                    MobileFavouriteId = newMobileFavourite.Id,
                    Count = 1,
                    isFavorite=true
                    
                };
                newMobileFavourite.Products.Add(favouriteProduct);
                _context.MobileFavourites.Add(newMobileFavourite);
                _context.SaveChanges();

            }
            else
            {
                var existMobileProduct = existMobileFavourite.Products.FirstOrDefault(p => p.ProductId == favouriteAdded.ProductId);
                if (existMobileProduct == null)
                {
                    MobileFavouriteProduct favouriteProduct = new()
                    {
                        ProductId = favouriteAdded.ProductId,
                        Count=1,
                        MobileFavouriteId=existMobileFavourite.Id,
                        isFavorite=true
                    };
                    existMobileFavourite.Products.Add(favouriteProduct);
                    _context.MobileFavouriteProducts.Add(favouriteProduct);
                    _context.SaveChanges();

                }
                else
                {
                    existMobileFavourite.Products.Remove(existMobileProduct);

                }
            }
            _context.SaveChanges();
            return Ok();
        }
        [HttpPost("checkIsFavourite")]
        public IActionResult CheckFavourite([FromForm] MobileFavouriteAdded favouriteAdded)
        {
            if (favouriteAdded.ProductId == null)
            {
                return BadRequest("id not found");
            }
            var existProduct = _context.Products.Include(p => p.Images).Include(p => p.Comments)
                .Include(p => p.Category).Include(p => p.Brand).Include(p => p.Features).OrderByDescending(p => p.Id).FirstOrDefault(p => p.Id == favouriteAdded.ProductId);
            if (existProduct == null) return BadRequest("Product  not found");
            var existMobileFavourite = _context.MobileFavourites.Include(p => p.Products).FirstOrDefault(p => p.EmailAddres == favouriteAdded.EmailAdress || (p.IpAddress == favouriteAdded.IpAdres && p.IpAddress != null));
            if (existMobileFavourite == null) return BadRequest("Favoruite yoxdu");
            var existMobileProduct=existMobileFavourite.Products.FirstOrDefault(p=>p.ProductId==favouriteAdded.ProductId);
            if (existMobileProduct == null) return BadRequest("Product yoxdur");
            return Ok(existMobileProduct.isFavorite);
        }

        [HttpPost("getallProduct")]
        public IActionResult GetAll([FromForm] string? ipAdress)
        {
            var existMobileFavourite = _context.MobileFavourites.Include(p => p.Products).ThenInclude(x => x.Product).ThenInclude(x => x.Category)
               .Include(p => p.Products).ThenInclude(p => p.Product).ThenInclude(p => p.Images)
               .FirstOrDefault(p => p.IpAddress == ipAdress);
            if (existMobileFavourite == null)
            {
                MobileFavourite newMobile = new()
                {
                    IpAddress = ipAdress,
                    Products = null
                };
                _context.MobileFavourites.Add(newMobile);
                _context.SaveChanges();
                return Ok(new ReturnMobileFavourite()
                {
                    Products = null,
                    IpAdres=ipAdress
                });
            }
            var returnMobileFavorite = new ReturnMobileFavourite()
            {
                IpAdres=ipAdress,
            };
            returnMobileFavorite.Products = existMobileFavourite.Products.Select(p => new ReturnFavouriteProduct()
            {
                CategoryName = p.Product.Category.Name,
                Name = p.Product.Name,
                id = p.Product.Id,
                Price = p.Product.Price,
                PricePercent = p.Product.PricePercent == null ? null : p.Product.PricePercent,
                Count = p.Product.Count,
                İmage = p.Product.Images[0]?.ImageUrl
            }).ToList();
            return Ok(returnMobileFavorite);
        }
        [HttpPost("getallProductwithEmail")]
        public IActionResult GetAllWithEmail([FromForm] string email)
        {
            var existMobileFavourite = _context.MobileFavourites.Include(p => p.Products).ThenInclude(x => x.Product).ThenInclude(x => x.Category)
               .Include(p => p.Products).ThenInclude(p => p.Product).ThenInclude(p => p.Images)
               .FirstOrDefault(p => p.EmailAddres == email );
            if (existMobileFavourite == null)
            {
                MobileFavourite newMobileFav = new()
                {
                    EmailAddres = email
                };
                _context.MobileFavourites.Add(newMobileFav);
                _context.SaveChanges();
                return Ok(new ReturnMobileFavourite()
                {
                    Email = email,
                    Products = null
                });
            }
            var returnMobileFavorite = new ReturnMobileFavourite()
            {
                Email = email,
            };
            returnMobileFavorite.Products = existMobileFavourite.Products.Select(p => new ReturnFavouriteProduct()
            {
                CategoryName = p.Product.Category.Name,
                Name = p.Product.Name,
                id = p.Product.Id,
                Price = p.Product.Price,
                PricePercent = p.Product.PricePercent == null ? null : p.Product.PricePercent,
                Count = p.Product.Count,
                İmage = p.Product.Images[0]?.ImageUrl
            }).ToList();
            return Ok(returnMobileFavorite);
        }
    
    }
}
