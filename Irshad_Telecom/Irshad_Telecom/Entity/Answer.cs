namespace Irshad_Telecom.Entity
{
    public class Answer:BaseEntity
    {
        public int AnswerHeaderId { get; set; }
        public AnswerHeader AnswerHeader { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }

    }
}
