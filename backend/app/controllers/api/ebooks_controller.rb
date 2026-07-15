module Api
  class EbooksController < ApplicationController
    before_action :set_ebook, only: [:show, :destroy, :download]

    # GET /api/ebooks?sort=recent|title|author
    def index
      ebooks = Ebook.sorted(params[:sort]).all
      render json: ebooks.map { |e| EbookSerializer.new(e).as_json(view: :list) }, status: :ok
    end

    # GET /api/ebooks/:id
    def show
      render json: EbookSerializer.new(@ebook).as_json(view: :detail), status: :ok
    end

    # GET /api/ebooks/search?q=keyword&sort=recent
    def search
      ebooks = Ebook.search_by(params[:q]).sorted(params[:sort])
      render json: {
        query: params[:q].to_s,
        count: ebooks.size,
        results: ebooks.map { |e| EbookSerializer.new(e).as_json(view: :list) }
      }, status: :ok
    end

    # POST /api/ebooks
    # multipart/form-data: title, author (optional), file, cover_image (optional)
    def create
      ebook = Ebook.new(ebook_params)

      if ebook.save
        render json: EbookSerializer.new(ebook).as_json(view: :detail), status: :created
      else
        render json: { error: "validation_failed", messages: ebook.errors.full_messages },
               status: :unprocessable_entity
      end
    end

    # DELETE /api/ebooks/:id
    def destroy
      @ebook.destroy
      head :no_content
    end

    # GET /api/ebooks/:id/download
    def download
      unless @ebook.file.attached?
        return render json: { error: "not_found", message: "No file attached to this ebook" },
                       status: :not_found
      end

      send_data @ebook.file.download,
                filename: @ebook.file.filename.to_s,
                type: @ebook.file.content_type,
                disposition: "attachment"
    end

    private

    def set_ebook
      @ebook = Ebook.find(params[:id])
    end

    def ebook_params
      params.require(:ebook).permit(:title, :author, :file, :cover_image)
    end
  end
end
