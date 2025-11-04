namespace Irshad_Telecom.Entity
{
    public class AnswerHeader
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public List<Answer>? Answers { get; set; }
        public AnswerHeader()
        {
            Answers = new List<Answer>();   
        }
    }
}
