using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.ProductDtos;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using QRCoder;
using System.Drawing;
using System.IO;
using System.Drawing.Imaging;
using System.Diagnostics.CodeAnalysis;
using SixLabors.ImageSharp;
using SixLabors.ImageSharp.Formats.Png;
using System.Net.Mail;
using System.Net;
using System.Net.Http;
using Irshad_Telecom.Services;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ProductController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly IWebHostEnvironment _web;
        private static List<string> _userTokens = new List<string>();
        private readonly FCMHelper _fcmHelper;

        public ProductController(AppDBContext context, IWebHostEnvironment web)
        {
            _context = context;
            _web = web;
        }

        [HttpPost("registerToken")]
        public IActionResult RegisterToken([FromBody] string token)
        {
            if (!_userTokens.Contains(token))
                _userTokens.Add(token);
            return Ok("Elave olundu");
        }

        [HttpPost("Create")]
      
        public async Task<IActionResult> Create([FromForm] ProductCreateDto createProductDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);

            var product = _context.Products.FirstOrDefault(x => x.Name.ToLower() == createProductDto.Name.ToLower() && !x.isDeleted);
            if (product != null)
            {
                return BadRequest("This product is exist");
            }

            Product newProduct = new();

            if(createProductDto.Files==null || !createProductDto.Files.Any())
            {
                return BadRequest("Sekiller bosdu");
            }
            foreach (var img in createProductDto.Files)
            {
                if (!img.ContentType.Contains("image"))
                {
                    return BadRequest("Please choose the image");
                }
                if (img.Length / 1024 > 5000)
                {
                    return BadRequest("Image is bigger than 5MB");
                }

                var newUrl = Guid.NewGuid().ToString() + Path.GetExtension(img.FileName);
                var path = Path.Combine(_web.WebRootPath, "product", newUrl);
                using (FileStream file = new FileStream(path, FileMode.Create))
                {
                    img.CopyTo(file);
                }

                ProductImage productImage = new ProductImage
                {
                    ImageUrl = newUrl,
                    CreatedTime = DateTime.Now,
                    isDeleted = false,
                    ProductId = newProduct.Id
                };

                newProduct.Images.Add(productImage);
                _context.ProductImages.Add(productImage);
            }

            newProduct.Name = createProductDto.Name;
            newProduct.ProductCode = Int64.Parse(GenerateUniqueRandomNumber());
            newProduct.isOnline = createProductDto.isOnline;
            newProduct.KampaniyaId = createProductDto.KampaniyaId;
            newProduct.CategoryId = createProductDto.CategoryId;
            newProduct.BrandId = createProductDto.BrandId;
            newProduct.Description = createProductDto.Description;
            newProduct.Count = createProductDto.Count;
            newProduct.ZemanetDate = createProductDto.ZemanetDate;
            newProduct.GoldZemanet = createProductDto.GoldZemanet;
            newProduct.Price = createProductDto.Price;
            newProduct.PricePercent = createProductDto.PricePercent;
            newProduct.GoldPrice = newProduct.GoldZemanet == false ? null : createProductDto.GoldPrice;
            _context.Products.Add(newProduct);
            _context.SaveChanges();
            await _fcmHelper.SendNotificationAsync(
           _userTokens,
           "Yeni Məhsul!",
           $"'{product.Name}' adlı məhsul əlavə olundu."
       );
            return Ok(StatusCodes.Status200OK);
        }

        //Product yarananda qrcode formada mektub gonderilmesi
        private byte[] GenerateQRCode(string productUrl)
        {
            var qrGenerator = new QRCodeGenerator();
            var qrCodeData = qrGenerator.CreateQrCode(productUrl, QRCodeGenerator.ECCLevel.Q);
            var qrCode = new QRCode(qrCodeData);

            using (var ms = new MemoryStream())
            {
                using (var image = qrCode.GetGraphic(20)) // 20 = QR codeun boyutu
                {
                    // SixLabors.ImageSharp ilə PNG formatında şəkil saxlamaq
                    image.Save(ms, new PngEncoder()); // PNG formatında encoder istifadə edirik
                }
                return ms.ToArray(); // QR kodunun PNG şəklindəki byte[] qaytarılır
            }
        }
        private async Task SendQRCodeToUsersAsync(int productId)
        {
            // Bütün istifadəçiləri əldə edirik
            var users = _context.Users.ToList();

            // Məhsulun URL-ni qururuq (productId istifadə edirik)
            string productUrl = $"http://localhost:3000/products/{productId}";

            // QR kodunu yaradırıq
            var qrCodeImage = GenerateQRCode(productUrl);

            // SMTP ilə e-poçt göndəririk
            foreach (var user in users)
            {
                var email = user.Email;

                var mailMessage = new MailMessage
                {
                    From = new MailAddress("ibrahimovnihad18@gmail.com"),
                    Subject = "New Product QR Code",
                    Body = "Scan this QR code to view the product details.",
                    IsBodyHtml = true
                };
                var attachment = new Attachment(new MemoryStream(qrCodeImage), "QRCode.png", "image/png");
                mailMessage.Attachments.Add(attachment);
                mailMessage.To.Add(email);

                using (var smtpClient = new SmtpClient("smtp.gmail.com"))
                {
                    smtpClient.Port = 587; // SMTP portu
                    smtpClient.Credentials = new NetworkCredential("ibrahimovnihad18@gmail.com", "scfe nnjk mmua ajll");
                    smtpClient.EnableSsl = true;

                    // E-poçtu göndəririk
                    await smtpClient.SendMailAsync(mailMessage);
                }
            }
        }
            [HttpPost("AddComment")]
        public IActionResult AddCOMMENT([FromForm]ProductCommentDto productCommentDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existProduct = _context.Products.Include(p=>p.Comments).FirstOrDefault(p => p.Id == productCommentDto.ProductId);
            if (existProduct == null) return BadRequest("Product not found");
            if (productCommentDto.Rating == 0)
            {
                return BadRequest("Rating 0 ola bilmez");
            }
            ProductComment newComment = new()
            {
                ProductId = productCommentDto.ProductId,
                Message = productCommentDto.Message,
                NameAndSurname = productCommentDto.NameAndSurname,
                isDeleted = false,
                IsRight = false,
            };
            existProduct.Comments.Add(newComment);
            _context.ProductComments.Add(newComment);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }

        static string GenerateUniqueRandomNumber()
        {
            Random rand = new Random();
            // 0-dan 9-a qədərki rəqəmləri bir array olaraq saxlayırıq
            var digits = Enumerable.Range(0, 10).ToList();

            // Nəticə stringini saxlayacaq
            string result = string.Empty;

            // Hər dəfə bir təsadüfi rəqəm seçirik və onu silirik
            for (int i = 0; i < 6; i++)
            {
                // Təsadüfi index seçirik
                int index = rand.Next(digits.Count);
                int selectedDigit = digits[index];

                // Seçilmiş rəqəmi nəticə stringinə əlavə edirik
                result += selectedDigit.ToString();

                // Seçilmiş rəqəmi listdən çıxarırıq ki, təkrarlamasın
                digits.RemoveAt(index);
            }

            return result;
        }

        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var products = _context.Products
                .Include(p => p.Brand)
                .Include(p => p.Features)

                .Include(p => p.Category).ThenInclude(p => p.ChildCategories)
                .Include(p => p.Comments)
                .Include(p => p.Images).OrderByDescending(p=>p.Id).ToList();
           
            var returnProducts = products.Select(p => new ReturnProductDto()
            {
                Name = p.Name,
                BrandName = p.Brand.Name,
                CategoryName = p.Category.Name,
                Kampaniya = p.Kampaniya,
                Description = p.Description == null ? null : p.Description,
                ZemanetDate = p.ZemanetDate,
                Price = p.Price,
                PricePercent = p.PricePercent == null ? null : p.PricePercent,
                GoldZemanet = p.GoldZemanet,
                GoldPrice = p.GoldZemanet == false ? null : p.GoldPrice,
                Id = p.Id,
                commentCount=p.Comments.Count!=0 ? p.Comments.Count() : 0,
                isDeleted = p.isDeleted,
                CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                ProductCode = p.ProductCode,
                Count=p.Count,
                Features = p.Features.Select(x => new ReturnProductFeatureDto()
                {
                    Key = x.Key,
                    Value = x.Value,
                }).ToList(),
                Comments = p.Comments.Select(a => new ReturnProductCommentDto()
                {
                    NameAndSurname = a.NameAndSurname,
                    Datetime = Convert.ToDateTime(a.CreatedTime.ToString("dddd, dd MMMM")).ToString(),
                    Message = a.Message,
                }).ToList(),
                ImageUrl = p.Images.Select(m => new ReturnProductImageDto()
                {
                    ImageUrl = m.ImageUrl,
                    Id = m.Id
                }).ToList()


            });
            
            return Ok(returnProducts);
        }
        [HttpDelete("id")]
        public IActionResult Delete(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existProduct = _context.Products.FirstOrDefault(p => p.Id == id);
            existProduct.isDeleted = true;
            existProduct.DeletedTime = DateTime.Now;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("GetById")]
        public IActionResult GetById(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existProduct = _context.Products.Include(p => p.Brand)
                .Include(p => p.Features)

                .Include(p => p.Category).ThenInclude(p => p.ChildCategories)
                .Include(p => p.Comments)
                .Include(p => p.Images).ToList().FirstOrDefault(p => p.Id == id);
            if (existProduct == null) return BadRequest("Product not found");
            var returnProduct = new ReturnProductDto()
            {
                Name = existProduct.Name,
                BrandName = existProduct.Brand.Name,
                CategoryName = existProduct.Category.Name,
                Kampaniya = existProduct.Kampaniya,
                Description = existProduct.Description == null ? null : existProduct.Description,
                ZemanetDate = existProduct.ZemanetDate,
                Price = existProduct.Price,
                PricePercent = existProduct.PricePercent == null ? null : existProduct.PricePercent,
                GoldZemanet = existProduct.GoldZemanet,
                GoldPrice = existProduct.GoldZemanet == false ? null : existProduct.GoldPrice,
                Id = existProduct.Id,
                isDeleted = existProduct.isDeleted,
                CreatedTime = Convert.ToDateTime(existProduct.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                ProductCode = existProduct.ProductCode,
                Count = existProduct.Count,
                Features = existProduct.Features.Select(x => new ReturnProductFeatureDto()
                {
                    Key = x.Key,
                    Value = x.Value,
                }).ToList(),
                Comments = existProduct.Comments.Select(a => new ReturnProductCommentDto()
                {
                    NameAndSurname = a.NameAndSurname,
                    Datetime = Convert.ToDateTime(a.CreatedTime.ToString("dddd, dd MMMM")).ToString(),
                    Message = a.Message,
                }).ToList(),
                ImageUrl = existProduct.Images.Select(m => new ReturnProductImageDto()
                {
                    ImageUrl = m.ImageUrl,
                    Id = m.Id
                }).ToList()
            };
            return Ok(returnProduct);
        }
        [HttpPost("AddFeature")]
        public IActionResult AddFeature([FromForm]CreateProductFeatureDto createProductFeatureDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existProduct = _context.Products.Include(p=>p.Features).FirstOrDefault(p => p.Id == createProductFeatureDto.ProductId);
            if(existProduct==null) return BadRequest("Product not found");
            var existFeature=existProduct.Features.FirstOrDefault(p=>p.Key.ToLower()==createProductFeatureDto.Key.ToLower());
            if(existFeature != null) { return BadRequest("Feature is exist"); }
            ProductFeature newFeature = new()
            {
                Key = createProductFeatureDto.Key,
                Value = createProductFeatureDto.Value,
                ProductId = existProduct.Id
            };
            existProduct.Features.Add(newFeature);
            _context.ProductFeatures.Add(newFeature);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        //[HttpPut("UpdateFeature")]

        [HttpGet("getPopular/{statusCode}")]
        public IActionResult GetByPopularAndNew(int? statusCode)
        {
            if (statusCode == null) return BadRequest("Xeta bas verdi");
            var products = _context.Products
                  .Include(p => p.Brand)
                  .Include(p => p.Features)

                  .Include(p => p.Category).ThenInclude(p => p.ChildCategories)
                  .Include(p => p.Comments)
                  .Include(p => p.Images).ToList();
            var returnProducts = products.Select(p => new ReturnProductDto()
            {
                Name = p.Name,
                BrandName = p.Brand.Name,
                CategoryName = p.Category.Name,
                Kampaniya = p.Kampaniya,
                Description = p.Description == null ? null : p.Description,
                ZemanetDate = p.ZemanetDate,
                Price = p.Price,
                PricePercent = p.PricePercent == null ? null : p.PricePercent,
                GoldZemanet = p.GoldZemanet,
                GoldPrice = p.GoldZemanet == false ? null : p.GoldPrice,
                Id = p.Id,
                isDeleted = p.isDeleted,
                CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                ProductCode = p.ProductCode,
                Count = p.Count,
                ClickNumber=p.ClickNumber,
                Features = p.Features.Select(x => new ReturnProductFeatureDto()
                {
                    Key = x.Key,
                    Value = x.Value,
                }).ToList(),
                Comments = p.Comments.Select(a => new ReturnProductCommentDto()
                {
                    NameAndSurname = a.NameAndSurname,
                    Datetime = Convert.ToDateTime(a.CreatedTime.ToString("dddd, dd MMMM")).ToString(),
                    Message = a.Message,
                }).ToList(),
                ImageUrl = p.Images.Select(m => new ReturnProductImageDto()
                {
                    ImageUrl = m.ImageUrl,
                    Id = m.Id
                }).ToList()


            });
            var result = statusCode == 1 ? returnProducts.OrderByDescending(p => p.ClickNumber).Take(10).ToList()
                : statusCode == 2 ? returnProducts.OrderByDescending(p => p.CreatedTime).Take(10).ToList()
                : returnProducts;
            return Ok(result);
        }

        [HttpPost("SendNotification")]
        public IActionResult SendMessage([FromForm]SendNotificationDto sendNotificationDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existProduct = _context.Products.Include(p=>p.ProductNotificiations).FirstOrDefault(p => p.Id == sendNotificationDto.ProductId);
            if (existProduct == null) return BadRequest("Product not found");
            ProductNotificiation NewproductNotificiation = new()
            {
                ProductId = sendNotificationDto.ProductId,
                Email = sendNotificationDto.Email,
                NameandSurname = sendNotificationDto.NameAndSurname
            };
            MailMessage mail = new MailMessage();
            mail.From = new MailAddress("ibrahimovnihad18@gmail.com","Irshad Telecom");
            mail.To.Add(sendNotificationDto.Email);
            mail.Subject = "Mehsul bildirisi";
            mail.Body = "Mehsul stokda var baxa bilersiniz... Tesekkurler";
            mail.IsBodyHtml = true; // HTML formatında göndərmək üçün

            SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587);
            smtp.Credentials = new NetworkCredential("ibrahimovnihad18@gmail.com", "scfe nnjk mmua ajll");

            smtp.EnableSsl = true;
            smtp.Send(mail);
            _context.ProductNotificiations.Add(NewproductNotificiation);
            existProduct.ProductNotificiations.Add(NewproductNotificiation);
            _context.SaveChanges();
            return Ok();
        }
    }
}
