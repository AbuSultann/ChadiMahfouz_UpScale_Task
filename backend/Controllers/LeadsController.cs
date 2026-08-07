using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using UpscaleLeads.Api.Data;
using UpscaleLeads.Api.DTOs;
using UpscaleLeads.Api.Models;

namespace UpscaleLeads.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class LeadsController(LeadsDbContext db) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<IReadOnlyList<LeadDto>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<IReadOnlyList<LeadDto>>> GetAll(
        [FromQuery] string? search,
        [FromQuery] LeadStatus? status,
        CancellationToken cancellationToken)
    {
        if (search?.Length > 100)
        {
            ModelState.AddModelError(nameof(search), "Search cannot exceed 100 characters.");
            return ValidationProblem(ModelState);
        }

        IQueryable<Lead> query = db.Leads.AsNoTracking();

        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim();
            query = query.Where(lead =>
                EF.Functions.Like(lead.Name, $"%{term}%") ||
                EF.Functions.Like(lead.Company, $"%{term}%"));
        }

        if (status.HasValue)
        {
            query = query.Where(lead => lead.Status == status.Value);
        }

        var leads = await query
            .OrderByDescending(lead => lead.LastContactDate)
            .ThenBy(lead => lead.Name)
            .Select(lead => lead.ToDto())
            .ToListAsync(cancellationToken);

        return Ok(leads);
    }

    [HttpGet("{id:int}")]
    [ProducesResponseType<LeadDto>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<LeadDto>> GetById(int id, CancellationToken cancellationToken)
    {
        var lead = await db.Leads.AsNoTracking()
            .SingleOrDefaultAsync(item => item.Id == id, cancellationToken);

        return lead is null ? NotFound() : Ok(lead.ToDto());
    }

    [HttpPost]
    [ProducesResponseType<LeadDto>(StatusCodes.Status201Created)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<LeadDto>> Create(LeadRequest request, CancellationToken cancellationToken)
    {
        var now = DateTime.UtcNow;
        var lead = new Lead
        {
            Name = string.Empty,
            Company = string.Empty,
            CreatedAt = now,
            UpdatedAt = now,
            LastContactDate = now.Date
        };
        lead.Apply(request, now);

        db.Leads.Add(lead);
        await db.SaveChangesAsync(cancellationToken);

        return CreatedAtAction(nameof(GetById), new { id = lead.Id }, lead.ToDto());
    }

    [HttpPut("{id:int}")]
    [ProducesResponseType<LeadDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<LeadDto>> Update(int id, LeadRequest request, CancellationToken cancellationToken)
    {
        var lead = await db.Leads.SingleOrDefaultAsync(item => item.Id == id, cancellationToken);
        if (lead is null)
        {
            return NotFound();
        }

        lead.Apply(request, DateTime.UtcNow);
        await db.SaveChangesAsync(cancellationToken);

        return Ok(lead.ToDto());
    }

    [HttpDelete("{id:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(int id, CancellationToken cancellationToken)
    {
        var lead = await db.Leads.SingleOrDefaultAsync(item => item.Id == id, cancellationToken);
        if (lead is null)
        {
            return NotFound();
        }

        db.Leads.Remove(lead);
        await db.SaveChangesAsync(cancellationToken);
        return NoContent();
    }
}
