namespace UpscaleLeads.Api.Models;

public sealed class Lead
{
    public int Id { get; set; }
    public required string Name { get; set; }
    public required string Company { get; set; }
    public string? Email { get; set; }
    public string? Phone { get; set; }
    public LeadStatus Status { get; set; }
    public DateTime LastContactDate { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
}
