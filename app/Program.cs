using Npgsql;

var builder = WebApplication.CreateBuilder(args);

// Reads ConnectionStrings__Main environment variable (set in compose.yaml)
var connectionString = builder.Configuration.GetConnectionString("Main")
    ?? throw new InvalidOperationException("Connection string 'Main' (ConnectionStrings__Main) is not set.");

builder.Services.AddSingleton(_ => NpgsqlDataSource.Create(connectionString));

var app = builder.Build();

// Helper to handle brief DB startup delays after `docker compose up`
static async Task<NpgsqlConnection> OpenConnectionWithRetryAsync(
    NpgsqlDataSource dataSource,
    CancellationToken ct,
    int maxAttempts = 5)
{
    for (var attempt = 1; ; attempt++)
    {
        try
        {
            return await dataSource.OpenConnectionAsync(ct);
        }
        catch (NpgsqlException) when (attempt < maxAttempts)
        {
            await Task.Delay(TimeSpan.FromSeconds(1), ct);
        }
    }
}

// 1. GET /health - Application and database connectivity status
app.MapGet("/health", async (NpgsqlDataSource db, CancellationToken ct) =>
{
    try
    {
        await using var conn = await OpenConnectionWithRetryAsync(db, ct, maxAttempts: 3);
        await using var cmd = new NpgsqlCommand("SELECT 1;", conn);
        await cmd.ExecuteScalarAsync(ct);

        return Results.Ok(new
        {
            status = "healthy",
            database = "connected",
            group = "group02"
        });
    }
    catch (Exception ex)
    {
        return Results.Json(
            new { status = "unhealthy", database = "disconnected", error = ex.Message },
            statusCode: StatusCodes.Status503ServiceUnavailable);
    }
});

// 2. GET /api/books - Lists all rows (SELECT)
app.MapGet("/api/books", async (NpgsqlDataSource db, CancellationToken ct) =>
{
    await using var conn = await OpenConnectionWithRetryAsync(db, ct);
    const string sql = """
        SELECT id, author_id, title, published_year
        FROM books
        ORDER BY id;
        """;

    await using var cmd = new NpgsqlCommand(sql, conn);
    await using var reader = await cmd.ExecuteReaderAsync(ct);

    var books = new List<object>();
    while (await reader.ReadAsync(ct))
    {
        books.Add(new
        {
            id = reader.GetInt32(0),
            author_id = reader.GetInt32(1),
            title = reader.GetString(2),
            published_year = reader.GetInt32(3)
        });
    }

    return Results.Ok(books);
});

// Optional extra listing endpoint for the second table
app.MapGet("/api/authors", async (NpgsqlDataSource db, CancellationToken ct) =>
{
    await using var conn = await OpenConnectionWithRetryAsync(db, ct);
    const string sql = """
        SELECT id, name, country
        FROM authors
        ORDER BY id;
        """;

    await using var cmd = new NpgsqlCommand(sql, conn);
    await using var reader = await cmd.ExecuteReaderAsync(ct);

    var authors = new List<object>();
    while (await reader.ReadAsync(ct))
    {
        authors.Add(new
        {
            id = reader.GetInt32(0),
            name = reader.GetString(1),
            country = reader.GetString(2)
        });
    }

    return Results.Ok(authors);
});

// 3. GET /api/books/{id} - Single row with parameterised query (WHERE id = @id)
app.MapGet("/api/books/{id:int}", async (int id, NpgsqlDataSource db, CancellationToken ct) =>
{
    await using var conn = await OpenConnectionWithRetryAsync(db, ct);
    const string sql = """
        SELECT id, author_id, title, published_year
        FROM books
        WHERE id = @id;
        """;

    await using var cmd = new NpgsqlCommand(sql, conn);
    cmd.Parameters.AddWithValue("id", id);

    await using var reader = await cmd.ExecuteReaderAsync(ct);
    if (!await reader.ReadAsync(ct))
    {
        return Results.NotFound(new { error = $"Book with id {id} not found." });
    }

    return Results.Ok(new
    {
        id = reader.GetInt32(0),
        author_id = reader.GetInt32(1),
        title = reader.GetString(2),
        published_year = reader.GetInt32(3)
    });
});

// 4. GET /api/report - Summary joining/grouping two tables (JOIN + GROUP BY)
app.MapGet("/api/report", async (NpgsqlDataSource db, CancellationToken ct) =>
{
    await using var conn = await OpenConnectionWithRetryAsync(db, ct);
    const string sql = """
        SELECT a.id, a.name, a.country, COUNT(b.id) AS book_count
        FROM authors a
        LEFT JOIN books b ON b.author_id = a.id
        GROUP BY a.id, a.name, a.country
        ORDER BY a.id;
        """;

    await using var cmd = new NpgsqlCommand(sql, conn);
    await using var reader = await cmd.ExecuteReaderAsync(ct);

    var report = new List<object>();
    while (await reader.ReadAsync(ct))
    {
        report.Add(new
        {
            author_id = reader.GetInt32(0),
            author_name = reader.GetString(1),
            country = reader.GetString(2),
            book_count = reader.GetInt64(3) // PostgreSQL COUNT() returns bigint (Int64)
        });
    }

    return Results.Ok(report);
});

app.Run();