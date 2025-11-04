namespace Irshad_Telecom.DTO.VakansiyaDtos
{
    public class SendVakansiyaCV
    {
        public int VakansiyaId { get; set; }
        public string Name { get; set; }
        public string Surname { get; set; }
        public string FatherName { get; set; }
        public string BirthDay { get; set; }
        public string Gender { get; set; }
        public string FamilyPosition { get; set; }
        public string Location { get; set; }
        public string LocationRepeat { get; set; }
        public string Email { get; set; }
        public string PhoneNumber { get; set; }
        public IFormFile? CvImage { get; set; }
        public IFormFile? ProfilImage { get; set; }
        public string LanguageLevel { get; set; }
        public int TiendaId { get; set; }
        public List<EducationDto>? Educations { get; set; }
        public List<PraktikaDto> Praktikas { get; set; }
        public  List<ComputerDto> Computers { get; set; }
        public SendVakansiyaCV()
        {
            Educations = new List<EducationDto>();
            Praktikas = new List<PraktikaDto>();
            Computers = new List<ComputerDto>();
        }


    }
}
