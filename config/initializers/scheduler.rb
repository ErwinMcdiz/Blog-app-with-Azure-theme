require 'rufus-scheduler'

# Run only when the Rails server is active
if defined?(Rails::Server)
  scheduler = Rufus::Scheduler.new

  # Check every minute if any post should now be published
  scheduler.every '1m' do
    Rails.logger.info "[Scheduler] Checking scheduled posts..."
    Post.where(published: false)
        .where.not(published_at: nil)
        .where('published_at <= ?', Time.current)
        .find_each do |post|
          post.update(published: true)
          Rails.logger.info "[Scheduler] Published: #{post.title}"
        end
  end
end
