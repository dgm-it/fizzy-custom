class Cards::TimeEntriesController < ApplicationController
  wrap_parameters :time_entry, include: %i[ duration_hours duration_minutes activity done project_id ]

  include CardScoped

  before_action :set_time_entry, only: %i[ show edit update destroy ]
  before_action :ensure_creatorship, only: %i[ edit update destroy ]

  def index
    fresh_when etag: @card.time_entries
  end

  def create
    @time_entry = @card.time_entries.create!(time_entry_params)

    respond_to do |format|
      format.turbo_stream
      format.json { render :show, status: :created, location: card_time_entry_path(@card, @time_entry, format: :json) }
    end
  end

  def show
  end

  def edit
  end

  def update
    @time_entry.update!(time_entry_params)

    respond_to do |format|
      format.turbo_stream
      format.json { render :show }
    end
  end

  def destroy
    @time_entry.destroy!

    respond_to do |format|
      format.turbo_stream
      format.json { head :no_content }
    end
  end

  private
    def set_time_entry
      @time_entry = @card.time_entries.find(params[:id])
    end

    def ensure_creatorship
      head :forbidden if Current.user != @time_entry.creator
    end

    def time_entry_params
      params.expect(time_entry: [ :duration_hours, :duration_minutes, :activity, :done, :project_id ])
    end
end
