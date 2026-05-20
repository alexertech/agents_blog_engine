class Post < ApplicationRecord
  has_many :comments, dependent: :destroy

  validates :title, presence: true
  validates :body, presence: true
  validates :slug, presence: true, uniqueness: true

  before_validation :generate_slug, on: :create

  scope :published, -> {
    where("published_at IS NOT NULL AND published_at <= ?", Time.current)
      .order(published_at: :desc)
  }

  def to_param
    slug
  end

  private

  def generate_slug
    return if title.blank?

    base = title.parameterize
    candidate = base
    counter = 2

    while Post.where(slug: candidate).where.not(id: id).exists?
      candidate = "#{base}-#{counter}"
      counter += 1
    end

    self.slug = candidate
  end
end
