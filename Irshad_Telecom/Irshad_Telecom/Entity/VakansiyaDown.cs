namespace Irshad_Telecom.Entity
{
    public class VakansiyaDown
    {
        public int Id { get; set; } 
        public string Value { get; set; }
        public bool isStrong { get; set; }
        public int UpId { get; set; }
        public bool isDeleted { get; set; }
        public VakansiyaUp VakansiyaUp { get; set; }

    }
}
