using Microsoft.EntityFrameworkCore;
using UpscaleLeads.Api.Models;

namespace UpscaleLeads.Api.Data;

public static class DbSeeder
{
    public static async Task SeedAsync(LeadsDbContext db)
    {
        if (await db.Leads.AnyAsync())
        {
            return;
        }

        var now = DateTime.UtcNow;
        db.Leads.AddRange(
            NewLead("Maya Haddad", "Cedar & Co.", "maya.haddad@example.com", "+961 70 555 014", LeadStatus.Qualified, now.AddDays(-2), now),
            NewLead("Omar Nasser", "Northstar Logistics", "omar.nasser@example.com", "+971 50 555 0182", LeadStatus.Contacted, now.AddDays(-5), now),
            NewLead("Sophie Martin", "Lumiere Retail", "sophie.martin@example.com", "+33 6 44 55 12 08", LeadStatus.New, now.AddDays(-1), now),
            NewLead("Daniel Chen", "Atlas Works", "daniel.chen@example.com", "+44 7700 900 124", LeadStatus.Won, now.AddDays(-12), now),
            NewLead("Nour Saad", "Blue Orbit Studio", "nour.saad@example.com", "+961 71 555 332", LeadStatus.Qualified, now.AddDays(-4), now),
            NewLead("Karim Mansour", "Vertex Advisory", "karim.mansour@example.com", "+971 52 555 0110", LeadStatus.Lost, now.AddDays(-18), now),
            NewLead("Elena Rossi", "Vela Hospitality", "elena.rossi@example.com", "+39 333 555 0190", LeadStatus.Contacted, now.AddDays(-7), now),
            NewLead("Layla Farah", "Juniper Health", "layla.farah@example.com", "+961 76 555 441", LeadStatus.New, now.Date, now));

        await db.SaveChangesAsync();
    }

    private static Lead NewLead(
        string name,
        string company,
        string email,
        string phone,
        LeadStatus status,
        DateTime lastContact,
        DateTime createdAt) => new()
        {
            Name = name,
            Company = company,
            Email = email,
            Phone = phone,
            Status = status,
            LastContactDate = lastContact.Date,
            CreatedAt = createdAt,
            UpdatedAt = createdAt
        };
}
