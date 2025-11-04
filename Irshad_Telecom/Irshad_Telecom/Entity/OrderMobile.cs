using Microsoft.AspNetCore.Components.Web;

namespace Irshad_Telecom.Entity
{
    public class OrderMobile
    {
        public string Message { get; set; }
        public int Id { get; set; }
        public DateTime CreatedTime { get; set; }
        public DateTime? DeletedTime { get; set; }
        public bool isDeleted { get; set; }
    }
}
