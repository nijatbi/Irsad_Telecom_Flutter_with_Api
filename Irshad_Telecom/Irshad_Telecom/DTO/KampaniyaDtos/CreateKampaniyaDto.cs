using FluentValidation;

namespace Irshad_Telecom.DTO.KampaniyaDtos
{
    public class CreateKampaniyaDto
    {
        public IFormFile formFile { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public DateTime EndTime { get; set; }   
    }
    //public class CreateKampaniyaDtoValidator:AbstractValidator<CreateKampaniyaDto>
    //{
    //    public CreateKampaniyaDtoValidator()
    //    {
    //        RuleFor(x => x.Title).NotEmpty().WithMessage("Zehmet olmasa tesvir hissesini doldurun").MaximumLength(200).WithMessage("200 simvoldan artiq olmamalidir");
    //        RuleFor(x => x.Description).NotEmpty().WithMessage("Zehmet olmasa basliq hissesini doldurun");
    //    }
    //}
}
