namespace Irshad_Telecom.Entity
{
    public class Vakansiya:BaseEntity
    {
        public string Title { get; set; }
        public string Description { get; set; }
        public List<VakansiyaUp>? VakansiyaUps { get; set; }
        public List<CV>? CVs { get; set; }
        public Vakansiya()
        {
            VakansiyaUps = new List<VakansiyaUp>();
            CVs = new List<CV>();

        }
    }
}
