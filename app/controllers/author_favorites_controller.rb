class AuthorFavoritesController < ApplicationController
  before_action :require_authentication
  before_action :set_author

  def create
    current_user.author_favorites.find_or_create_by!(author: @author)
    redirect_back fallback_location: authors_path, notice: "작성자를 찜했습니다."
  rescue ActiveRecord::RecordInvalid => e
    redirect_back fallback_location: authors_path, alert: e.record.errors.full_messages.to_sentence
  end

  def destroy
    current_user.author_favorites.where(author: @author).destroy_all
    redirect_back fallback_location: authors_path, notice: "작성자 찜을 해제했습니다."
  end

  private

  def set_author
    @author = User.find_by!(slug: params[:author_id])
  end
end
