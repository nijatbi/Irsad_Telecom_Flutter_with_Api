namespace Irshad_Telecom.Entity
{
    public class ComputerEducation
    {
        public int Id { get; set; } 
        public string Name { get; set; }
        public int CvId { get; set; }
        public CV CV { get; set; }  
    }
}
