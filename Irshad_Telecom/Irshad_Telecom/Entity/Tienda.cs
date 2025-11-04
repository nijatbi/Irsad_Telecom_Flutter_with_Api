namespace Irshad_Telecom.Entity
{
    public class Tienda:BaseEntity
    {
        public bool IsService { get; set; }
        public string Location { get; set; }
        public string WorkTime { get; set; }
        public string LangitudeandLatitude { get; set; }
        public int CityId { get; set; }
        public City City { get; set; }
        public string Name { get; set; }
    }
}
