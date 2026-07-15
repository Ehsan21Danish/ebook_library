# Creates a handful of demo ebooks so the shelf UI isn't empty on first run.
# Run with: bin/rails db:seed
# Requires a couple of small sample PDFs in db/seed_files/ (see README).

seed_dir = Rails.root.join("db", "seed_files")

demo_books = [
  { title: "The Pragmatic Bookshelf", author: "A. Developer" },
  { title: "Notes on API Design",     author: "Sam Rivera" },
  { title: "Flutter in Practice",     author: "J. Chen" }
]

demo_books.each do |attrs|
  next if Ebook.exists?(title: attrs[:title])

  sample_pdf = seed_dir.join("sample.pdf")
  next unless File.exist?(sample_pdf)

  Ebook.create!(
    title: attrs[:title],
    author: attrs[:author],
    file: {
      io: File.open(sample_pdf),
      filename: "#{attrs[:title].parameterize}.pdf",
      content_type: "application/pdf"
    }
  )
end

puts "Seeded #{Ebook.count} ebook(s)."
