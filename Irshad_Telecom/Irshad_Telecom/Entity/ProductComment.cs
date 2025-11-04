namespace Irshad_Telecom.Entity
{
    public class ProductComment:BaseEntity
    {
        public int ProductId { get; set; }
        public Product Product { get; set; }
        public string NameAndSurname { get; set; }
        public string Message { get; set; }
        public int Rating { get; set; }
        public bool IsRight { get; set; }
    }
}
