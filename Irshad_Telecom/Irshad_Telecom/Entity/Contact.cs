namespace Irshad_Telecom.Entity
{
    public class Contact:BaseEntity
    {
        public string Name { get; set; }
        public string Email { get; set; }   
        public string Phone { get; set; }
        public string Company {  get; set; }
        public string Datetime { get; set; }
         public string Message { get; set; }
    }
}
