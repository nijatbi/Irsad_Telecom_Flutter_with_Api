namespace Irshad_Telecom.Entity
{
    public class ReplyCVMessage
    {
        public int Id { get; set; }
        public DateTime SendTime {  get; set; } 
        public int CVid { get; set; }
        public CV CV { get; set; }
        public string Message {  get; set; }    
        public string Email { get; set; }
    }
}
