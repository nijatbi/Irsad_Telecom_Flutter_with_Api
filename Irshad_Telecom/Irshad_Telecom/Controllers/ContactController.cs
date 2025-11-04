using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components.Forms;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.Net.Mail;
using System.Net;
namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ContactController : ControllerBase
    {
        private readonly AppDBContext _context;

        public ContactController(AppDBContext context)
        {
            _context = context;
        }
        [HttpPost]
        public IActionResult Contact([FromForm]ContactDto contactDto)
        {
            if(!ModelState.IsValid) return  BadRequest(ModelState);
            Contact newContact = new()
            {
                Name = contactDto.Name,
                Email = contactDto.Email,
                Phone = contactDto.Phone,
                Message = contactDto.Message,
                Datetime = contactDto.Datetime,
                Company = contactDto.Company,
            };
            _context.Contacts.Add(newContact);
            _context.SaveChanges();
        return Ok(StatusCodes.Status200OK);
        }
        [Authorize(Roles = "Admin")]
        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var contact = _context.Contacts.ToList();
            var returnContact = contact.Select(x => new ReturnContactDto()
            {
                Name = x.Name,
                Email = x.Email,
                Phone = x.Phone,
                isDeleted=x.isDeleted,
                Message = x.Message,
                Company = x.Company,
                Datetime = x.CreatedTime.ToString().Split('T')[0].Split(' ')[0],
                DeletedTime = x.DeletedTime == null ? null : x.DeletedTime.ToString().Split('T')[0].Split(' ')[0],

                Id = x.Id
            });
            return Ok(returnContact);
        }
        [Authorize(Roles ="Admin")]
        [HttpDelete("{id}")] 
        public IActionResult Delete(int? id)
        {
            if(id==null) return BadRequest("Id not fount");
            var existContact = _context.Contacts.FirstOrDefault(p => !p.isDeleted && p.Id == id);
            if (existContact == null) return BadRequest("Not found");
            existContact.isDeleted = true;
            existContact.DeletedTime=DateTime.Now;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpPost("SearchContact/{search}")]
        public IActionResult Search(string?search)
        {
            var contact = _context.Contacts.ToList();
            var returnContact = contact.Select(x => new ReturnContactDto()
            {
                Name = x.Name,
                Email = x.Email,
                Phone = x.Phone,
                isDeleted = x.isDeleted,
                Message = x.Message,
                Company = x.Company,
                Datetime = x.CreatedTime.ToString().Split('T')[0].Split(' ')[0],


                Id = x.Id

            });
            if (search == null || search == "")
            {
                return Ok(returnContact);
            }
            else
            {
                return Ok(returnContact.Where(p => p.Name.ToLower().Contains(search.ToLower())));
            }
        }

        [Authorize(Roles = "Admin")]
        [HttpGet("GetById/{id}")]
        public IActionResult GetById(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existContact=_context.Contacts.FirstOrDefault(p=>p.Id == id);
            if (existContact == null) return BadRequest("Contact not found");
            var returnContact = new ReturnContactDto()
            {
                Name = existContact.Name,
                Email = existContact.Email,
                DeletedTime = existContact.DeletedTime == null ? null : existContact.DeletedTime.ToString().Split('T')[0].Split(' ')[0],
                Phone = existContact.Phone,
                isDeleted = existContact.isDeleted,
                Message = existContact.Message,
                Company = existContact.Company,
                Datetime = existContact.CreatedTime.ToString().Split('T')[0].Split(' ')[0],
                Id = existContact.Id
            };
            return Ok(returnContact);
        }
        
        
        [Authorize(Roles = "Admin")]

        [HttpPost("ReplyMessage")]
        public IActionResult SendMessage(ReplyContactDto replyContactDto)
        {
            if (replyContactDto.Id == null) return BadRequest("Id not found");
            if (replyContactDto.Message== null) return BadRequest("Message hissesini bos buraxmayin");
            var existContact= _context.Contacts.FirstOrDefault(p=>p.Id==replyContactDto.Id);
            if (existContact == null) return BadRequest("Contact not found");
            ReplyContact replyContact = new ReplyContact()
            {
                Message = replyContactDto.Message,
                ContactId= existContact.Id  
            };
            MailMessage mail = new MailMessage();
            mail.From = new MailAddress("ibrahimovnihad18@gmail.com", "Irshad Telecom");
            mail.To.Add(new MailAddress(existContact.Email));
            mail.Subject = "Cavab mektubu";
            mail.Body = $"{replyContactDto.Message}";
            mail.IsBodyHtml = true;
            SmtpClient smtpClient = new SmtpClient();
            smtpClient.Host = "smtp.gmail.com";
            smtpClient.Port = 587;
            smtpClient.EnableSsl = true;
            smtpClient.Credentials = new NetworkCredential("ibrahimovnihad18@gmail.com", "ikpy ivtb nbdz rjcz");
            smtpClient.Send(mail); 
            _context.ReplyContacts.Add(replyContact);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }

        [HttpPost("sendOrderMobile")]
        public IActionResult MobileMessage(string? mesage)
        {
            if (mesage == null) return BadRequest("Mesaj nulldur");
            OrderMobile newOrder = new()
            {
                Message = mesage,
                CreatedTime = DateTime.Now,
                isDeleted = false
            };
            _context.OrderMobiles.Add(newOrder);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK); 
        }
    }
}
