namespace Irshad_Telecom.Entity
{
    public class CV:BaseEntity
    {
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
        public string? CvImage { get; set; }
        public string ? ProfilImage { get; set; }
        public List<Education>? Educations { get; set; }
        public List<WorkPraktica> WorkPrakticas { get; set; }   
        public string LanguageLevel { get; set; }
        public int TiendaId { get; set; }
        public Tienda Tienda { get; set; }
        public int VakansiyaId { get; set; }
        public Vakansiya Vakansiya { get; set; }    
        public List<ComputerEducation> ComputerEducations { get; set; } 
        public CV()
        {
            Educations = new List<Education>();
            WorkPrakticas= new List<WorkPraktica>();
            ComputerEducations = new List<ComputerEducation>(); 
        }
    }
}
