
using System;
using System.Linq;
using EFGetStarted;
using Microsoft.EntityFrameworkCore;

using var db = new BloggingContext();

Console.WriteLine($"Database path: {db.DbPath}");
db.Add(new Blog { Url = "http://sample.com" });
await db.SaveChangesAsync();

// read
Console.WriteLine("Querying for a blog");
var blog = await db.blogs
    .OrderBy(b => b.BlogId)
    .FirstAsync();

// update
Console.WriteLine("Updating the blog and adding a post");
blog.Url = "https://sample.com/blogs";
blog.Posts.Add(
    new Post { Title = "Hello World", Content = "My first post" }
    );
await db.SaveChangesAsync();

// delete
Console.WriteLine("Delete the blog");
db.Remove(blog);
await db.SaveChangesAsync();
