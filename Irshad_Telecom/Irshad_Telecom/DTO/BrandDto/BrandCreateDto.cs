using FluentValidation;

namespace Irshad_Telecom.DTO.BrandDto
{
    public class BrandCreateDto
    {
        public string Name { get; set; }
        public IFormFile formFile { get; set; }
    }
    public class BrandCreateValidatorDto:AbstractValidator<BrandCreateDto> {
        public BrandCreateValidatorDto()
        {
            RuleFor(x => x.Name).MaximumLength(50).WithMessage("50 simvoldan coxdur");
        }
    }
}
