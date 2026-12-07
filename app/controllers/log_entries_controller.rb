class LogEntriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_galaxy
  before_action :require_gm

  PAGE_SIZE = 50

  def index
    @limit = [params[:limit].to_i, PAGE_SIZE].max
    @total = @galaxy.log_entries.count
    @log_entries = @galaxy.log_entries.newest_first.limit(@limit)
  end

  private

  def set_galaxy
    @galaxy = Galaxy.find(params[:galaxy_id])
  end

  def require_gm
    require_gm!(@galaxy, "Only the GM can view the log.")
  end
end
