require "rails_helper"

RSpec.describe "Api::Ebooks", type: :request do
  let(:pdf_file) do
    fixture_file_upload("sample.pdf", "application/pdf")
  end

  let(:txt_file) do
    fixture_file_upload("sample.txt", "text/plain")
  end

  describe "GET /api/ebooks" do
    it "returns an empty list when the library has no ebooks" do
      get "/api/ebooks"

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq([])
    end

    it "returns all ebooks with list-view fields" do
      create_list(:ebook, 3)

      get "/api/ebooks"

      body = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
      expect(body.size).to eq(3)
      expect(body.first.keys).to include("id", "title", "author", "file_type", "download_url")
    end

    it "sorts by title when sort=title is given" do
      create(:ebook, title: "Zebra Notes")
      create(:ebook, title: "Alpha Notes")

      get "/api/ebooks", params: { sort: "title" }

      titles = JSON.parse(response.body).map { |e| e["title"] }
      expect(titles).to eq(["Alpha Notes", "Zebra Notes"])
    end
  end

  describe "GET /api/ebooks/:id" do
    it "returns ebook detail including a read_url" do
      ebook = create(:ebook)

      get "/api/ebooks/#{ebook.id}"

      body = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
      expect(body["id"]).to eq(ebook.id)
      expect(body["read_url"]).to be_present
    end

    it "returns 404 for a missing ebook" do
      get "/api/ebooks/999999"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/ebooks" do
    it "creates an ebook with a valid PDF and metadata" do
      expect {
        post "/api/ebooks", params: {
          ebook: { title: "Domain-Driven Design", author: "Eric Evans", file: pdf_file }
        }
      }.to change(Ebook, :count).by(1)

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["title"]).to eq("Domain-Driven Design")
      expect(body["file_type"]).to eq("application/pdf")
    end

    it "rejects an upload with no title" do
      post "/api/ebooks", params: { ebook: { file: pdf_file } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["messages"]).to include(a_string_matching(/Title/))
    end

    it "rejects an upload with no file attached" do
      post "/api/ebooks", params: { ebook: { title: "No File Here" } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["messages"]).to include(a_string_matching(/File/))
    end

    it "rejects an unsupported file type" do
      post "/api/ebooks", params: { ebook: { title: "Bad Type", file: txt_file } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["messages"].join).to match(/PDF or EPUB/)
    end
  end

  describe "GET /api/ebooks/search" do
    before do
      create(:ebook, title: "Ruby on Rails Guide", author: "DHH")
      create(:ebook, title: "Flutter Essentials", author: "Jane Author")
    end

    it "finds ebooks by title" do
      get "/api/ebooks/search", params: { q: "rails" }

      body = JSON.parse(response.body)
      expect(body["count"]).to eq(1)
      expect(body["results"].first["title"]).to eq("Ruby on Rails Guide")
    end

    it "finds ebooks by author, case-insensitively" do
      get "/api/ebooks/search", params: { q: "jane" }

      body = JSON.parse(response.body)
      expect(body["count"]).to eq(1)
      expect(body["results"].first["author"]).to eq("Jane Author")
    end

    it "returns an empty result set for no matches" do
      get "/api/ebooks/search", params: { q: "nonexistent-book-xyz" }

      body = JSON.parse(response.body)
      expect(body["count"]).to eq(0)
      expect(body["results"]).to eq([])
    end

    it "returns everything when the query is blank" do
      get "/api/ebooks/search", params: { q: "" }

      expect(JSON.parse(response.body)["count"]).to eq(2)
    end
  end

  describe "GET /api/ebooks/:id/download" do
    it "streams the file with an attachment content-disposition" do
      ebook = create(:ebook, title: "Downloadable Book")

      get "/api/ebooks/#{ebook.id}/download"

      expect(response).to have_http_status(:ok)
      expect(response.headers["Content-Type"]).to eq("application/pdf")
      expect(response.headers["Content-Disposition"]).to include("attachment")
    end

    it "returns 404 when the ebook does not exist" do
      get "/api/ebooks/999999/download"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /api/ebooks/:id" do
    it "deletes the ebook and its attached file" do
      ebook = create(:ebook)

      expect {
        delete "/api/ebooks/#{ebook.id}"
      }.to change(Ebook, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end

    it "returns 404 when deleting an ebook that doesn't exist" do
      delete "/api/ebooks/999999"

      expect(response).to have_http_status(:not_found)
    end
  end
end
