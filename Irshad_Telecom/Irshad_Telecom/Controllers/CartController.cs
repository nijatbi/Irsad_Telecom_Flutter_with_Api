using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO;
using Irshad_Telecom.DTO.BasketDto;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Net;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class CartController : ControllerBase
    {
        private readonly AppDBContext _context;

        public CartController(AppDBContext context)
        {
            _context = context;
        }
        //[HttpPost("CreateCart")]
        //public IActionResult CreateCart([FromBody] string? ipAddres)
        //{
        //    if (ipAddres == null) { return BadRequest("Ip addres gonderilmedi"); }
        //    var cart = _context.Carts.Include(p=>p.Products).FirstOrDefault(p => p.IpAddress == ipAddres);
        //    if (cart == null)
        //    {
        //        cart = new Cart()
        //        {
        //            IpAddress = ipAddres,
        //            LastTime = DateTime.UtcNow
        //        };
        //        _context.Carts.Add(cart);
        //    }
        //    else
        //    {
        //        cart.LastTime = DateTime.UtcNow;
        //        _context.Carts.Update(cart);
        //    }
        //    _context.SaveChangesAsync();

        //    return Ok(StatusCodes.Status200OK);
        //}
        [HttpDelete("DeleteCart")]
        public IActionResult DeleteCart()
        {
            var expirationTime = DateTime.UtcNow.AddMinutes(-20);
            var inactiveCarts = _context.Carts.Where(c => c.LastTime < expirationTime).ToList();

            if (inactiveCarts.Any())
            {
                _context.Carts.RemoveRange(inactiveCarts);
                _context.SaveChanges();
            }

            return Ok(new { message = $"{inactiveCarts.Count} səbət silindi." });

        }
        [HttpGet("getall")]
        public IActionResult GetAll()
        {
            var carts = _context.Carts.Include(p => p.Products).ToList();
            var result = carts.Select(p => new ReturnBasketDto()
            {
                LastTime = p.LastTime,
                IpAddress = p.IpAddress,
                Products = p.Products.Select(x => new ReturnBasketProductDto()
                {
                    CategoryName = x.CategoryName,
                    Name = x.Name,
                    Count = x.Count,
                    Price = x.Price,
                    Productİd = x.ProductId,
                    Id = x.Id,
                    ImageUrl = x.ImageUrl,
                    PricePercent = x.PricePercent,
                }).ToList()
            });
            return Ok(result);
        }
        [HttpPost("AddToBasket")]
        public IActionResult AddtoBasket(CreateBasketDto basketDto)
        {
            if (basketDto.IpAddress == null) { return BadRequest("Ip addres gonderilmedi"); }
            var cart = _context.Carts.Include(p => p.Products).FirstOrDefault(p => p.IpAddress == basketDto.IpAddress);
            if (cart == null)
            {
                cart = new Cart()
                {
                    IpAddress = basketDto.IpAddress,
                    LastTime = DateTime.UtcNow
                };
                _context.Carts.Add(cart);
            }
            else
            {
                cart.LastTime = DateTime.UtcNow;
                _context.Carts.Update(cart);
            }

            var existProduct = _context.Products.Include(p => p.Category).Include(p => p.Brand).Include(p => p.Images).FirstOrDefault(p => p.Id == basketDto.ProductId);
            if (existProduct == null) { return BadRequest("Product not found"); }
            BasketProduct newBasketProduct = new()
            {
                ProductId = existProduct.Id,
                CartId = cart.Id,
                Name = existProduct.Name,
                Price = existProduct.Price,
                PricePercent = existProduct.PricePercent,
                ImageUrl = existProduct.Images[0].ImageUrl,
                Count = 1,
                CategoryName = existProduct.Category.Name,
            };
            cart.IpAddress = basketDto.IpAddress;
            cart.Products.Add(newBasketProduct);
            cart.LastTime = DateTime.UtcNow;
            _context.SaveChanges();
            return Ok(new { message = "Mehsul elave olundu" });
        }
        [HttpPost("DeleteProduct")]
        public IActionResult Delete(CreateBasketDto basketDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existCart = _context.Carts.Include(p => p.Products).FirstOrDefault(p => p.IpAddress == basketDto.IpAddress);
            if (existCart == null) { return BadRequest("Basket not found"); }
            var existProduct = existCart.Products.FirstOrDefault(p => p.Id == basketDto.ProductId);
            if (existProduct == null) { return BadRequest("Product Not found"); }
            existCart.Products.Remove(existProduct);
            _context.SaveChanges();
            return Ok("Mehsul silindi");
        }
        [HttpPost("Increase")]
        public IActionResult IncreaseProductCount(CreateBasketDto basketDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existCart = _context.Carts.Include(p => p.Products).FirstOrDefault(p => p.IpAddress == basketDto.IpAddress);
            if (existCart == null) { return BadRequest("Basket not found"); }
            var existProduct = existCart.Products.FirstOrDefault(p => p.Id == basketDto.ProductId);
            if (existProduct == null) { return BadRequest("Product Not found"); }
            existProduct.Count++;
            _context.SaveChanges();
            return Ok("Mehsulun sayi artdi");
        }
        [HttpPost("Decrease")]
        public IActionResult DecreaseProductCount(CreateBasketDto basketDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existCart = _context.Carts.Include(p => p.Products).FirstOrDefault(p => p.IpAddress == basketDto.IpAddress);
            if (existCart == null) { return BadRequest("Basket not found"); }
            var existProduct = existCart.Products.FirstOrDefault(p => p.Id == basketDto.ProductId);
            if (existProduct == null) { return BadRequest("Product Not found"); }
            if (existProduct.Count == 1)
            {
                existCart.Products.Remove(existProduct);
            }
            else
            {
                existProduct.Count--; ;
            }
            _context.SaveChanges();
            return Ok("Mehsulun sayi azaldi");
        }

        [HttpGet("GetProducts/{ipAddress}")]
        public IActionResult GetByIp(string? ipAddress)
        {
            if (ipAddress == null) return BadRequest("Ip not found");
            var existCart = _context.Carts.Include(p => p.Products).FirstOrDefault(p => p.IpAddress == ipAddress);
            var result = new ReturnBasketDto()
            {
                Id = existCart.Id,
                IpAddress = ipAddress,
                LastTime = existCart.LastTime,
                Products = existCart.Products.Select(x => new ReturnBasketProductDto()
                {
                    Id = x.Id,
                    CategoryName = x.CategoryName,
                    Name = x.Name,
                    PricePercent = x.PricePercent,
                    Price = x.Price,
                    Productİd=x.ProductId,
                    Count = x.Count,
                    ImageUrl = x.ImageUrl,
                }).ToList()
            };
            return Ok(result);
        }
        //[HttpGet("GetProduct")]
        //public IActionResult GetProduct(CreateBasketDto basketDto)
        //{
        //    if (!ModelState.IsValid) return BadRequest(ModelState);
        //    var existCart=_context.Carts.Include(p=>p.Products).FirstOrDefault(p=>p.IpAddress==basketDto.IpAddress);
            
        //}
    }
}
