using Irshad_Telecom.DAL;
using Irshad_Telecom.DTO.TiendaDtos;
using Irshad_Telecom.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Irshad_Telecom.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class TiendaController : ControllerBase
    {
        private readonly AppDBContext _context;

        public TiendaController(AppDBContext context)
        {
            _context = context;
        }
        //[Authorize(Roles ="Admin")]
        [HttpPost("CreateTienda")]
        public IActionResult Create([FromForm]CreateTiendaDto createTiendaDto)
        {
            if(!ModelState.IsValid) return BadRequest(ModelState);
            var existTienda=_context.Tiendas.FirstOrDefault(p=>p.isDeleted==false && p.Name.ToLower()==createTiendaDto.Name.ToLower());
            if (existTienda != null) { return BadRequest("Bu adli magaza movcuddur"); }
            var existCity = _context.Citys.FirstOrDefault(p => p.Id == createTiendaDto.CityId);
            if (existCity == null) { return BadRequest("Bele seher movcud deil"); }
            Tienda newTienda = new()
            {
                Name = createTiendaDto.Name,
                IsService = createTiendaDto.IsService,
                LangitudeandLatitude = createTiendaDto.LangitudeandLatitude,
                WorkTime = createTiendaDto.WorkTime,
                Location = createTiendaDto.Location,
                CityId = createTiendaDto.CityId,
            };
           
            existCity.Tiendas.Add(newTienda);
            _context.Tiendas.Add(newTienda);
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpGet("GetAll")]
        public IActionResult GetAll()
        {
            var existTiendas=_context.Tiendas.OrderByDescending(p=>p.Id).Include(p=>p.City).ToList();
            var returnTienda = existTiendas.Select(p => new ReturnTiendaDto()
            {
                Name = p.Name,
                IsService = p.IsService,
                Location = p.Location,
                Id=p.Id,
                LangitudeandLatitude = p.LangitudeandLatitude,
                CityName =p.City.Name,
                CityId = p.CityId,
                iSDeleted=p.isDeleted,
                WorkTime = p.WorkTime,
            });
            return Ok(returnTienda);
        }
        [HttpGet("{id}")]
        public IActionResult GetById(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existTienda=_context.Tiendas.Include(p=>p.City).FirstOrDefault(p=>p.Id==id);
            if (existTienda == null) return BadRequest("Tienda not exist");
            return Ok(new ReturnTiendaDto()
            {
                Name = existTienda.Name,
                IsService = existTienda.IsService,
                Id=existTienda.Id,
                Location = existTienda.Location,
                iSDeleted=existTienda.isDeleted,
                WorkTime = existTienda.WorkTime,
                LangitudeandLatitude = existTienda.LangitudeandLatitude,
                CityId = existTienda.CityId,
                CityName = existTienda.City.Name,
            });
        }
        [HttpDelete("{id}")]
        public IActionResult Delete(int? id)
        {
            if (id == null) return BadRequest("Id not found");
            var existTienda = _context.Tiendas.FirstOrDefault(p => p.isDeleted == false && p.Id == id);
            if (existTienda == null) return BadRequest("Tienda not exist");
            existTienda.isDeleted=true;
            existTienda.DeletedTime=DateTime.Now;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpPut("Update")]
        public IActionResult Update(int?id,UpdateTiendaDto updateTiendaDto)
        {
            if (id == null) return BadRequest("Id not found");
            var existTienda=_context.Tiendas.FirstOrDefault(p=>!p.isDeleted && p.Id == id);
            if (existTienda == null) return BadRequest("Magaza movcud deyil");
            var existTiendaWithName=_context.Tiendas.Any(p=>p.Id!=id && p.Name.ToLower()==updateTiendaDto.Name.ToLower());
            if (existTiendaWithName)
            {
                return BadRequest("Bele adli magaza movcuddur");
            }
            existTienda.LangitudeandLatitude=updateTiendaDto.LangitudeandLatitude;
            existTienda.WorkTime = updateTiendaDto.WorkTime;
            existTienda.IsService=updateTiendaDto.IsService;
            existTienda.Name=updateTiendaDto.Name;
            existTienda.Location=updateTiendaDto.Location;
            existTienda.CityId=updateTiendaDto.CityId;
            _context.SaveChanges();
            return Ok(StatusCodes.Status200OK);
        }
        [HttpPost("GetLocation/{statusCode}")]
        public IActionResult GetLocaiton(int? statusCode) {
            if (statusCode == null)
            {
                var bakiLocation = _context.Tiendas.Where(p => p.City.Name.ToLower() == "bakı" && p.isDeleted == false).ToList();
                return Ok(bakiLocation);

            };
            var existTiendas = _context.Tiendas.Include(p=>p.City).Where(p => !p.isDeleted).ToList();
            var returnTienda = existTiendas.Select(p => new ReturnTiendaDto()
            {
                Name = p.Name,
                IsService = p.IsService,
                Location = p.Location,
                Id = p.Id,
                LangitudeandLatitude=p.LangitudeandLatitude,
                CityName = p.City.Name,
                CityId = p.CityId,
                iSDeleted = p.isDeleted,
                WorkTime = p.WorkTime,
            });
            var result = statusCode == 1 ? returnTienda.Where(p => p.iSDeleted == false && p.CityName.ToLower() == "bakı" && p.IsService == false).ToList()
                : statusCode == 2 ? returnTienda.Where(p => p.CityName.ToLower() != "bakı" &&p.iSDeleted==false && p.IsService==false).ToList()
                : statusCode == 3 ? returnTienda.Where(p => p.IsService == true && p.iSDeleted==false).ToList() : returnTienda.OrderByDescending(p=>p.Id).ToList();

            return Ok(result);
        
        }
        [HttpGet("OnlyBaki")]
        public IActionResult getBaku()
        {
            var existTiendas = _context.Tiendas.Include(p=>p.City).Where(p => p.isDeleted == false && p.City.Name.ToLower() == "bakı" && p.IsService==false).ToList();
            var returnTienda = existTiendas.Select(p => new ReturnTiendaDto()
            {
                Name = p.Name,
                IsService = p.IsService,
                Location = p.Location,
                Id = p.Id,
                LangitudeandLatitude = p.LangitudeandLatitude,
                CityName = p.City.Name,
                CityId = p.CityId,
                iSDeleted = p.isDeleted,
                WorkTime = p.WorkTime,
            });
            return Ok(returnTienda);
        }
    }
}
