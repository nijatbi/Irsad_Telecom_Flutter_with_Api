namespace Irshad_Telecom.Entity
{
    public class WorkPraktica:BaseEntity
    {
        public string Name { get; set; }
        public int StartTime { get; set; }
        public int EndTime { get; set; }
        public int CvId { get; set; }
        public CV CV { get; set; }  

    }
}
