using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO;
using Irshad_Telecom.DTO.CategoryDto;
using Irshad_Telecom.DTO.VakansiyaDtos;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Net.Mail;
using System.Net;
using System.Globalization;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class VakansiyaController : ControllerBase
    {
        private readonly AppDBContext _context;
        private readonly IWebHostEnvironment _web;
        public VakansiyaController(AppDBContext context, IWebHostEnvironment web)
        {
            _context = context;
            _web = web;
        }
        [HttpPost("Create")]
        public IActionResult Create([FromForm]CreateVakansiyaDto createVakansiyaDto)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            var existVakansiya=_context.Vakansiyas.FirstOrDefault(p=>p.isDeleted==false && p.Title.ToLower()==createVakansiyaDto.Title.ToLower());
            if (existVakansiya != null) { return BadRequest("This vakansiya is exist"); }
            Vakansiya newVkanasiya = new()
            {
                Title = createVakansiyaDto.Title,
                Description = createVakansiyaDto.Description,
            };
            _context.Vakansiyas.Add(newVkanasiya);
            _context.SaveChanges(); 
            return Ok(StatusCodes.Status200OK);
        }
        [Authorize(Roles ="Admin")]
        [HttpPost("AddDown")]
        public IActionResult AddFeature([FromForm]AddFeature addFeature)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existVakansiya = _context.Vakansiyas.FirstOrDefault(p => p.Id == addFeature.VakansiyaId);
            if(existVakansiya==null) { return BadRequest("Vakansiay not found"); }
            var existVakansiyaUp = _context.VakansiyaUps.FirstOrDefault(p => p.Id == addFeature.VakansiyaUpId);
            if(existVakansiyaUp==null) { return BadRequest("Up not found"); }
            VakansiyaDown newVakansiyaDown = new()
            {
                isDeleted = false,
                isStrong = addFeature.isStrong,
                Value = addFeature.Value,
                UpId = addFeature.VakansiyaUpId,
                VakansiyaUp=existVakansiyaUp,
            };
            existVakansiyaUp.Downs.Add(newVakansiyaDown);
            _context.VakansiyaDowns.Add(newVakansiyaDown);
            existVakansiya.VakansiyaUps.Add(existVakansiyaUp);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("{id}")]
        public IActionResult GetById(int? id)
        {
            if(id==null) { return BadRequest("Id not found"); }
            var existVakansiya=_context.Vakansiyas.Include(p=>p.CVs).ThenInclude(p=>p.Tienda).Include(p=>p.VakansiyaUps).ThenInclude(p=>p.Downs).FirstOrDefault(p=>p.Id== id);    
            if(existVakansiya==null) { return BadRequest("Vakansiya not found"); }
            var returnvakansiyaUp = existVakansiya.VakansiyaUps.Select(p => new ReturnVakansiyaUp()
            {
                Name = p.Name,
                Downs = p.Downs.Select(a=>new ReturnVakansiyaDown()
                {
                    Id= a.Id,
                    isStrong=a.isStrong,
                    Value=a.Value,
                    VakansiyaUpId=p.Id
                }).ToList(),
                
                

            });
            var returnVakansiya = new ReturnVakansiya()
            {
                Title = existVakansiya.Title,
                Description = existVakansiya.Description,
                returnVakansiyaUps = returnvakansiyaUp.ToList(),
                ReturnCVdtos = existVakansiya.CVs.Select(c => new ReturnCVdto()
                {
                    Name = c.Name,
                    Surname = c.Surname,
                    FatherName = c.FatherName,
                    FamilyPosition = c.FamilyPosition,
                    Gender = c.Gender,
                    Email = c.Email,
                    PhoneNumber = c.PhoneNumber,
                    BirthDay = c.BirthDay,
                    CvImage = c.CvImage == null ? null : c.CvImage,
                    ProfilImage = c.ProfilImage == null ? null : c.ProfilImage,
                    Location = c.Location,
                    LocationRepeat = c.LocationRepeat,
                    VakansiyaName = c.Vakansiya.Title,
                    TiendaName = c.Tienda.Name
                }).ToList()
            };
            return Ok(returnVakansiya);
        }

        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var vakansiyas = _context.Vakansiyas.Include(p=>p.CVs).ThenInclude(p=>p.Tienda).OrderByDescending(p=>p.Id).Include(p => p.VakansiyaUps).ThenInclude(p => p.Downs).ToList();
            var returnVakansiya = vakansiyas.Select(p => new ReturnVakansiya()
            {
                Title = p.Title,
                Description = p.Description,
                IsDeleted = p.isDeleted,
                CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                Id = p.Id,
                returnVakansiyaUps = p.VakansiyaUps.Select(a => new ReturnVakansiyaUp()
                {
                    Name = a.Name,
                    Downs = a.Downs.Select(d => new ReturnVakansiyaDown()
                    {
                        isStrong = d.isStrong,
                        Value = d.Value,
                        Id = d.Id,
                        VakansiyaUpId = a.Id
                    }).ToList()
                }).ToList(),
                ReturnCVdtos = p.CVs.Select(c => new ReturnCVdto()
                {
                    Name = c.Name,
                    Surname = c.Surname,
                    FatherName = c.FatherName,
                    FamilyPosition = c.FamilyPosition,
                    Gender = c.Gender,
                    Email = c.Email,
                    PhoneNumber = c.PhoneNumber,
                    BirthDay = c.BirthDay,
                    CvImage = c.CvImage == null ? null : c.CvImage,
                    ProfilImage = c.ProfilImage == null ? null : c.ProfilImage,
                    Location = c.Location,
                    LocationRepeat = c.LocationRepeat,
                    VakansiyaName=c.Vakansiya.Title,
                    TiendaName=c.Tienda.Name
                }).ToList()
            }); ;
            return Ok(returnVakansiya);
        }

        [HttpPost("SendCV")]
        public IActionResult SendCV([FromForm]SendVakansiyaCV sendVakansiyaCV)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            if (!sendVakansiyaCV.CvImage.ContentType.Contains("image") || !sendVakansiyaCV.ProfilImage.ContentType.Contains("image"))
            {
                return BadRequest("Please choose the image");
            }
            if (sendVakansiyaCV.CvImage.Length / 1024 > 5000 || sendVakansiyaCV.ProfilImage.Length / 1024 > 5000)
            {
                return BadRequest("Image is bigger 5NB");
            }
            CV newCV = new()
            {
                Name = sendVakansiyaCV.Name,
                Surname = sendVakansiyaCV.Surname,
                FatherName = sendVakansiyaCV.FatherName,
                BirthDay = sendVakansiyaCV.BirthDay,
                Location = sendVakansiyaCV.Location,
                FamilyPosition = sendVakansiyaCV.FamilyPosition,
                VakansiyaId = sendVakansiyaCV.VakansiyaId,
                Vakansiya=_context.Vakansiyas.FirstOrDefault(p=>p.Id==sendVakansiyaCV.VakansiyaId),
                Gender = sendVakansiyaCV.Gender,
                Email = sendVakansiyaCV.Email,
                PhoneNumber = sendVakansiyaCV.PhoneNumber,
                LocationRepeat = sendVakansiyaCV.LocationRepeat,
                LanguageLevel = sendVakansiyaCV.LanguageLevel,
                TiendaId = sendVakansiyaCV.TiendaId,
                isDeleted = false,
                CreatedTime = DateTime.Now,
                Tienda = _context.Tiendas.FirstOrDefault(p => p.Id == sendVakansiyaCV.TiendaId)

            };
            var newUrl1 = Guid.NewGuid().ToString() + sendVakansiyaCV.CvImage.FileName;
            var path1 = Path.Combine(_web.WebRootPath, "vakansiya", newUrl1);
            using (FileStream file = new FileStream(path1, FileMode.Create))
            {
                sendVakansiyaCV.CvImage.CopyTo(file);
            }
            newCV.CvImage = newUrl1;

            var newUrl2 = Guid.NewGuid().ToString() + sendVakansiyaCV.ProfilImage.FileName;
            var path2 = Path.Combine(_web.WebRootPath, "vakansiya", newUrl2);
            using (FileStream file = new FileStream(path2, FileMode.Create))
            {
                sendVakansiyaCV.CvImage.CopyTo(file);
            }
            newCV.ProfilImage = newUrl1;
            foreach (var item in sendVakansiyaCV.Computers)
            {
                ComputerEducation computerEducation = new();
                computerEducation.CvId = newCV.Id;
                computerEducation.Name=item.Name;
                computerEducation.CV = newCV;
                newCV.ComputerEducations.Add(computerEducation);
            }
            foreach (var item in sendVakansiyaCV.Educations)
            {
                Education newEducation = new();
                newEducation.CvId=newCV.Id;
                newEducation.Name = item.Name;
                newEducation.StartTime = item.StartTime;
                newEducation.CV = newCV;
                newEducation.EndTime=item.EndTime;
                newCV.Educations.Add(newEducation);
            }
            foreach (var item in sendVakansiyaCV.Praktikas)
            {
                WorkPraktica praktika = new();
                praktika.CvId= newCV.Id;
                praktika.isDeleted = false;
                praktika.CreatedTime = DateTime.Now;

                praktika.Name=item.Name;
                praktika.StartTime = item.StartTime;
                praktika.EndTime = item.EndTime;
                praktika.CV = newCV;
                newCV.WorkPrakticas.Add(praktika);
            }
            _context.CVs.Add(newCV);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [Authorize(Roles ="Admin")]
        [HttpDelete("{id}")]
        public IActionResult Delete(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existVakansiya = _context.Vakansiyas.FirstOrDefault(p => p.Id == id);
            if (existVakansiya == null) return BadRequest("Vakansiya not found");
            existVakansiya.isDeleted = true;
            existVakansiya.DeletedTime = DateTime.Now;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }

        [HttpGet("GetUp")]
        public IActionResult Get()
        {
            var existUps=_context.VakansiyaUps.Where(p=>p.isDeleted==false).ToList();
            return Ok(existUps);
        }
        [Authorize(Roles ="Admin")]
        [HttpGet("GetCV/{name}")]
        public IActionResult GetCv(string? name)
        {
            if (name == null) return BadRequest("Vakansiya NOT FOUND");
            var existVakansiya = _context.Vakansiyas.Include(p => p.CVs).ThenInclude(p => p.Tienda).Include(p => p.VakansiyaUps).ThenInclude(p => p.Downs).FirstOrDefault(p => p.Title.ToLower().Contains(name.ToLower()));
            var returnvakansiyaUp = existVakansiya.VakansiyaUps.Select(p => new ReturnVakansiyaUp()
            {
                Name = p.Name,
                Downs = p.Downs.Select(a => new ReturnVakansiyaDown()
                {
                    Id = a.Id,
                    isStrong = a.isStrong,
                    Value = a.Value,
                    VakansiyaUpId = p.Id
                }).ToList(),



            });
            var returnVakansiya = new ReturnVakansiya()
            {
                Title = existVakansiya.Title,
                Description = existVakansiya.Description,
                CreatedTime= Convert.ToDateTime(existVakansiya.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                Id =existVakansiya.Id,
                returnVakansiyaUps = returnvakansiyaUp.ToList(),
                ReturnCVdtos = existVakansiya.CVs.Select(c => new ReturnCVdto()
                {
                    Name = c.Name,
                    Surname = c.Surname,
                    FatherName = c.FatherName,
                    FamilyPosition = c.FamilyPosition,
                    Gender = c.Gender,
                    Id=c.Id,
                    Email = c.Email,
                    isDeleted=c.isDeleted,
                    PhoneNumber = c.PhoneNumber,
                    BirthDay = c.BirthDay,
                    CvImage = c.CvImage == null ? null : c.CvImage,
                    ProfilImage = c.ProfilImage == null ? null : c.ProfilImage,
                    Location = c.Location,
                    LocationRepeat = c.LocationRepeat,
                    VakansiyaName = c.Vakansiya.Title,
                    TiendaName = c.Tienda.Name
                }).ToList()
            };
            return Ok(returnVakansiya);
        }
        [Authorize(Roles ="Admin")]

        [HttpDelete("cvdelete/{id}")]
        public IActionResult DeleteCV(int? id)
        {
            if(id==null) return BadRequest("Id not found");
            var existCv = _context.CVs.FirstOrDefault(p => p.Id == id);
            if (existCv == null) return BadRequest("CV not found");
            existCv.isDeleted = true;
            existCv.DeletedTime = DateTime.Now;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        //[Authorize(Roles ="Admin")]
        [HttpGet("searchcvlist/{search}")]
        public IActionResult SearchCV(string? search)
        {
            var cvs=_context.CVs.Include(p=>p.Tienda).Where(p=>p.Name.ToLower().Contains(search.ToLower()) || p.Surname.ToLower().Contains(search.ToLower()) || p.FatherName.ToLower().Contains(search.ToLower()));
            var returnCv = cvs.Select(c => new ReturnCVdto()
            {
                Name = c.Name,
                Surname = c.Surname,
                FatherName = c.FatherName,
                FamilyPosition = c.FamilyPosition,
                Gender = c.Gender,
                Id = c.Id,
                Email = c.Email,
                isDeleted = c.isDeleted,
                PhoneNumber = c.PhoneNumber,
                BirthDay = c.BirthDay,
                CvImage = c.CvImage == null ? null : c.CvImage,
                ProfilImage = c.ProfilImage == null ? null : c.ProfilImage,
                Location = c.Location,
                LocationRepeat = c.LocationRepeat,
                VakansiyaName = c.Vakansiya.Title,
                TiendaName = c.Tienda.Name
            });
            return Ok(returnCv);

        }
        [Authorize(Roles ="Admin")]

        [HttpPost("SendMessage")]
        public IActionResult SendMessage([FromForm]SendMessageCVDto sendMessageCVDto)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState);
            var existCV=_context.CVs.FirstOrDefault(p=>p.Email==sendMessageCVDto.Email);    
            if(existCV==null) return BadRequest("CV not found");
            ReplyCVMessage replyCVMessage = new();
            replyCVMessage.Email = sendMessageCVDto.Email;
            replyCVMessage.Message = sendMessageCVDto.Message;
            replyCVMessage.CVid = existCV.Id;
            replyCVMessage.CV = existCV;
            MailMessage mail = new MailMessage();
            mail.From = new MailAddress("ibrahimovnihad18@gmail.com", "Irshad Telecom");
            mail.To.Add(new MailAddress(sendMessageCVDto.Email));
            mail.Subject = "Cavab mektubu";
            mail.Body = $"{sendMessageCVDto.Message}";
            mail.IsBodyHtml = true;
            SmtpClient smtpClient = new SmtpClient();
            smtpClient.Host = "smtp.gmail.com";
            smtpClient.Port = 587;
            smtpClient.EnableSsl = true;
            smtpClient.Credentials = new NetworkCredential("ibrahimovnihad18@gmail.com", "ikpy ivtb nbdz rjcz");
            smtpClient.Send(mail);
            _context.ReplyCVMessages.Add(replyCVMessage);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("SearchVakansiya/{search}")]
        public IActionResult SearchVakansiya(string? search)
        {
            var existVakansiyas = _context.Vakansiyas.Include(p => p.CVs).ThenInclude(p => p.Tienda).OrderByDescending(p => p.Id).Include(p => p.VakansiyaUps).ThenInclude(p => p.Downs).Where(p => p.Title.ToLower().Contains(search.ToLower()));
            var returnVakansiya = existVakansiyas.Select(p => new ReturnVakansiya()
            {
                Title = p.Title,
                Description = p.Description,
                IsDeleted = p.isDeleted,
                CreatedTime = Convert.ToDateTime(p.CreatedTime.ToString("yyyy-MM-dd HH:mm:ss")).ToString(),
                Id = p.Id,
                returnVakansiyaUps = p.VakansiyaUps.Select(a => new ReturnVakansiyaUp()
                {
                    Name = a.Name,
                    Downs = a.Downs.Select(d => new ReturnVakansiyaDown()
                    {
                        isStrong = d.isStrong,
                        Value = d.Value,
                        Id = d.Id,
                        VakansiyaUpId = a.Id
                    }).ToList()
                }).ToList(),
                ReturnCVdtos = p.CVs.Select(c => new ReturnCVdto()
                {
                    Name = c.Name,
                    Surname = c.Surname,
                    FatherName = c.FatherName,
                    FamilyPosition = c.FamilyPosition,
                    Gender = c.Gender,
                    Email = c.Email,
                    PhoneNumber = c.PhoneNumber,
                    BirthDay = c.BirthDay,
                    CvImage = c.CvImage == null ? null : c.CvImage,
                    ProfilImage = c.ProfilImage == null ? null : c.ProfilImage,
                    Location = c.Location,
                    LocationRepeat = c.LocationRepeat,
                    VakansiyaName = c.Vakansiya.Title,
                    TiendaName = c.Tienda.Name
                }).ToList()
            });
            return Ok(returnVakansiya);
        }
    }
}
