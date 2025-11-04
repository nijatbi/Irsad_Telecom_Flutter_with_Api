namespace Irshad_Telecom.DTO.TiendaDtos
{
    public class CreateTiendaDto
    {
        public string Name { get; set; }
        public string Location { get; set; }
        public string WorkTime { get; set; }
        public string LangitudeandLatitude { get; set; }
        public int CityId { get; set; }
        public bool IsService { get; set; }

    }
}
