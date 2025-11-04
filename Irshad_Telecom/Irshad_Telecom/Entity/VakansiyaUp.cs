namespace Irshad_Telecom.Entity
{
    public class VakansiyaUp
    {
        public int Id { get; set; } 
        public string Name { get; set; }    
        public bool isDeleted { get; set; }
        public int VakansiyaId { get; set; }
        public Vakansiya Vakansiya { get; set; }    
        public List<VakansiyaDown>? Downs { get; set; }
        public VakansiyaUp()
        {
            Downs = new List<VakansiyaDown>();
        }
    }
}
