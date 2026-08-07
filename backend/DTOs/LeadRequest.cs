using System.ComponentModel.DataAnnotations;
using UpscaleLeads.Api.Models;

namespace UpscaleLeads.Api.DTOs;

public sealed class LeadRequest
{
    [Required, StringLength(100, MinimumLength = 2)]
    public string Name { get; init; } = string.Empty;

    [Required, StringLength(120, MinimumLength = 2)]
    public string Company { get; init; } = string.Empty;

    [EmailAddress, StringLength(254)]
    public string? Email { get; init; }

    [RegularExpression(@"^[0-9+()\-\.\s]{7,30}$", ErrorMessage = "Phone contains unsupported characters or has an invalid length.")]
    public string? Phone { get; init; }

    [Required]
    public LeadStatus? Status { get; init; }

    public DateTime? LastContactDate { get; init; }
}
