using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class OfferController : ControllerBase
    {
        private readonly AppDBContext _context;

        public OfferController(AppDBContext context)
        {
            _context = context;
        }
        [HttpPost]
        public IActionResult SendOffer([FromForm]OfferDto offerDto)
        {
            if(!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            Offer newOffer = new Offer()
            {
                NameAndSurname = offerDto.NameAndSurname,
                PhoneNumber = offerDto.Phone,
                Message = offerDto.Message,
            };
            _context.Offers.Add(newOffer);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var offers = _context.Offers.ToList();
            var returnOfffers = offers.Select(x => new ReturnOfferDto()
            {
                Message = x.Message,
                Id=x.Id,
                NameAndSurname = x.NameAndSurname,
                Phone = x.PhoneNumber,
                isDeleted = x.isDeleted,
                SendTime = x.CreatedTime
            });
            return Ok(returnOfffers);
        }
        [Authorize(Roles ="Admin")]
        [HttpDelete("{id}")]
        public IActionResult Delete(int? id)
        {
            if (id == null) return BadRequest("id not found");
            var existOffer = _context.Offers.FirstOrDefault(p => p.Id == id);
            existOffer.isDeleted = true;
            existOffer.DeletedTime=DateTime.Now;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("Search/{name}")]
        public IActionResult Get(string ? name) {
            var existOffers = _context.Offers.Where(p => p.NameAndSurname.ToLower().Contains(name.ToLower()));
            var returnOfffers=existOffers.Select(x => new ReturnOfferDto()
            {
                Message = x.Message,
                Id = x.Id,
                NameAndSurname = x.NameAndSurname,
                Phone = x.PhoneNumber,
                isDeleted = x.isDeleted,
                SendTime = x.CreatedTime
            });
            return Ok(returnOfffers);

        }
        [HttpGet("getById/{id}")]
        public IActionResult GetbYiD(int? id)
        {
            if (id == null) return BadRequest("Id null");
            var existOffer = _context.Offers.FirstOrDefault(p => p.Id == id);
            if (existOffer == null) return BadRequest("OFffer null");
            return Ok(new ReturnOfferDto()
            {
                Message = existOffer.Message,
                Id = existOffer.Id,
                NameAndSurname = existOffer.NameAndSurname,
                Phone = existOffer.PhoneNumber,
                isDeleted = existOffer.isDeleted,
                SendTime = existOffer.CreatedTime

            });
        }

    }
}
