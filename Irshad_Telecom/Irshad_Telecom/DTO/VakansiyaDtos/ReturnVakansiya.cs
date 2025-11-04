namespace Irshad_Telecom.DTO.VakansiyaDtos
{
    public class ReturnVakansiya
    {
        public int Id { get; set; }
        public bool IsDeleted { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public string CreatedTime { get; set; }
        public List<ReturnCVdto>? ReturnCVdtos { get; set; }

        public List<ReturnVakansiyaUp>? returnVakansiyaUps { get; set; }
        public ReturnVakansiya()
        {
            returnVakansiyaUps=new List<ReturnVakansiyaUp>();
            ReturnCVdtos = new List<ReturnCVdto>();
        }
    }
}
