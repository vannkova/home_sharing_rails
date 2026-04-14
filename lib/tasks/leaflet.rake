namespace :leaflet do
  desc "Copy Leaflet marker icons into public/leaflet/"
  task :icons do
    require "fileutils"
    src = Rails.root.join("node_modules/leaflet/dist/images")
    dst = Rails.root.join("public/leaflet")
    FileUtils.mkdir_p(dst)
    FileUtils.cp(Dir.glob("#{src}/marker-*.png"), dst)
  end
end

if Rake::Task.task_defined?("assets:precompile")
  Rake::Task["assets:precompile"].enhance(["leaflet:icons"])
end
