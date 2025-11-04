using Microsoft.AspNetCore.Identity;

namespace Irshad_Telecom.Entity
{
    public class AppUser:IdentityUser
    {
        public DateTime? CreatedTime { get; set; }  
        public bool isDeleted { get; set; }
        public  DateTime? DeletedTime { get; set; }
        public DateTime? UpdatedTime { get; set; }
        public bool IsSubscribe { get; set; }
        public string? FullName { get; set; }
        public string? FinCode { get; set; }
        public string? CustomerCode { get; set; }
        public bool Status{ get; set; }
        public bool IsSubs { get; set; }
        public string? Image { get; set; }  
    }
}
