require "rails_helper"

RSpec.describe Ebook, type: :model do
  it "is valid with a title and an attached PDF" do
    ebook = build(:ebook, title: "Valid Book")
    expect(ebook).to be_valid
  end

  it "is invalid without a title" do
    ebook = build(:ebook, title: nil)
    expect(ebook).not_to be_valid
    expect(ebook.errors[:title]).to be_present
  end

  it "is invalid without an attached file" do
    ebook = Ebook.new(title: "No File")
    expect(ebook).not_to be_valid
    expect(ebook.errors[:file]).to be_present
  end

  it "derives file_name and file_size from the attached file on create" do
    ebook = create(:ebook, title: "Metadata Check")
    expect(ebook.file_name).to eq("sample.pdf")
    expect(ebook.file_size).to be_positive
  end

  describe ".search_by" do
    it "matches partial, case-insensitive titles" do
      match = create(:ebook, title: "Understanding Rails")
      create(:ebook, title: "Something Else")

      expect(Ebook.search_by("rails")).to contain_exactly(match)
    end
  end
end
