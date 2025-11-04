namespace Irshad_Telecom.DTO.VakansiyaDtos
{
    public class ReturnVakansiyaUp
    {
        public string Name { get; set; }
        public List<ReturnVakansiyaDown>? Downs { get; set; }
        public ReturnVakansiyaUp()
        {
            Downs=new List<ReturnVakansiyaDown>();
        }
    }
}
