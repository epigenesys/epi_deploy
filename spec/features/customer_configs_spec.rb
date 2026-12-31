require "spec_helper"
require "support/aruba_helper"

describe "Customer configuration links", :bundle, type: :aruba do
  before do
    write_file "config/deploy/demo.rb", <<~RUBY
      server :local, roles: %w[app]
      set :release_path, Pathname.new(Dir.pwd)
    RUBY
  end

  it "skips the check for a stage without a customer" do
    run_command_and_stop "bundle exec cap demo epi_deploy:symlink_customer_configs"

    expect(all_output).not_to include("Not symlinking customer configuration")
  end

  it "still warns if a configured customer's file is missing" do
    append_to_file "config/deploy/demo.rb", 'set :current_customer, "acme"'

    run_command_and_stop "bundle exec cap demo epi_deploy:symlink_customer_configs"

    expect(all_output).to include("config/customers/customer_settings/acme.yml not found")
  end

  it "links the selected customer's settings" do
    append_to_file "config/deploy/demo.rb", 'set :current_customer, "acme"'
    write_file "config/customers/customer_settings/acme.yml", "name: Acme"

    run_command_and_stop "bundle exec cap demo epi_deploy:symlink_customer_configs"

    expect(File.readlink(expand_path("config/customer_settings.yml"))).to eq(
      expand_path("config/customers/customer_settings/acme.yml")
    )
  end
end
