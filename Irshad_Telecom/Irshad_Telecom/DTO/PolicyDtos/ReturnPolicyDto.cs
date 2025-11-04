namespace Irshad_Telecom.DTO.PolicyDtos
{
    public class ReturnPolicyDto
    {
        public int Id { get; set; }
        public string Key { get; set; }
        public string Value { get; set; }
        public bool IsDeleted { get; set; }
        public string? DeletedTime { get; set; }
        public string? UpdatedTime { get; set; }
        public string Datetime { get; set; }
    }
}
