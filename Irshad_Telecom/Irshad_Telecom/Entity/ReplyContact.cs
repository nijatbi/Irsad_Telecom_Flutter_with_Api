namespace Irshad_Telecom.Entity
{
    public class ReplyContact:BaseEntity
    {
        public int ContactId { get; set; }
        public Contact Contact { get; set; }
        public string Message { get; set; }
    }
}
