# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"
require "securerandom"

class PluginsDashboardTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(
      email: "dashboard-admin-#{SecureRandom.hex(4)}@example.com",
      password: "Password123!",
      password_confirmation: "Password123!"
    )
    @member = User.create!(
      email: "dashboard-member-#{SecureRandom.hex(4)}@example.com",
      password: "Password123!",
      password_confirmation: "Password123!"
    )
    workspace = Workspace.create!(name: "A Dashboard Workspace #{SecureRandom.hex(3)}")
    @root = RecordingStudio.create_root_recording!(workspace, actor: Current.actor)
    Current.actor = @admin
    RecordingStudioAccessible.bootstrap_owner_access!(recording: @root, actor: @admin)
    RecordingStudioAccessible.grant_access(
      recording: @root,
      actor: @member,
      role: "view",
      manager_actor: @admin
    )
  end

  teardown do
    Current.actor = nil
  end

  test "workspace admin sees a row of unconnected plugin cards" do
    sign_in_and_switch(@admin)

    get dashboard_path("plugins")

    assert_response :success
    assert_select "[data-dashboard=plugins] [data-dashboard-row=installable_plugins]"
    assert_select "[data-dashboard-placement=installable_plugins][data-dashboard-state=content]"
    assert_select "[data-dashboard-row=installable_plugins]", text: /Plugins/
    assert_select "[data-dashboard-row=installable_plugins] a[href='/recording_studio_plugins/']",
                  text: "Show more"
    refute_includes response.body, "recording_studio.plugins.dashboard.row_title"
    refute_includes response.body, "recording_studio.plugins.dashboard.show_more"
    assert_includes response.body, "Google Drive"
    assert_includes response.body, "Dropbox"
    assert_includes response.body, "ChatGPT"
    assert_includes response.body, "Grok Bot"
    refute_includes css_select("[data-dashboard-placement=installable_plugins]").text, "Calendar"
    assert_select "[data-dashboard-placement=installable_plugins] a[href='/recording_studio_plugins/'][data-turbo-frame='_top']",
                  minimum: 2
    assert_select "[data-dashboard-placement=installable_plugins] a[href='/recording_studio_plugins/'][target='_blank']",
                  count: 0
    assert_select "[data-dashboard-placement=installable_plugins] a[href='https://chatgpt.com'][data-turbo-frame='_top'][target='_blank']",
                  text: "ChatGPT"
    assert_select "[data-dashboard-placement=installable_plugins] a[href='https://grok.com'][data-turbo-frame='_top'][target='_blank']",
                  text: "Grok Bot"
    assert_select "[data-dashboard-placement=installable_plugins] svg[aria-hidden='true'] path[d*='M14.25 6.087c0-.355']"
  end

  test "member cards omit workspace plugins" do
    sign_in_and_switch(@member)

    get dashboard_path("plugins")

    assert_response :success
    assert_select "[data-dashboard-placement=installable_plugins][data-dashboard-state=content]"
    assert_includes response.body, "ChatGPT"
    assert_includes response.body, "Grok Bot"
    refute_includes response.body, "Google Drive"
    refute_includes response.body, "Dropbox"
    refute_includes response.body, "Calendar"
    assert_select "[data-dashboard-row=installable_plugins] a", text: "Show more", count: 0
  end

  test "connected workspace plugins stay on the row with a Connected badge" do
    sign_in_and_switch(@admin)
    connect_workspace!("google_drive")
    connect_workspace!("dropbox")

    get dashboard_path("plugins")

    assert_response :success
    assert_select "[data-dashboard-placement=installable_plugins][data-dashboard-state=content]"
    placement = css_select("[data-dashboard-placement=installable_plugins]")
    assert_includes placement.text, "Google Drive"
    assert_includes placement.text, "Dropbox"
    refute_includes placement.text, "Nothing to connect right now."
    assert_select "[data-dashboard-placement=installable_plugins] span[class*='badge-success']",
                  text: "Connected",
                  count: 2
  end

  test "empty state renders when nothing is left to connect" do
    sign_in_and_switch(@admin)
    RecordingStudioPlugins.configuration.hidden_keys = RecordingStudioPlugins.all.map(&:key)

    get dashboard_path("plugins")

    assert_response :success
    assert_select "[data-dashboard-placement=installable_plugins][data-dashboard-state=empty]"
    assert_includes response.body, "Nothing to connect right now."
    refute_includes response.body, "recording_studio.plugins.dashboard.empty"
    refute_includes response.body, "Google Drive"
    assert_select "[data-dashboard-row=installable_plugins] a", text: "Show more", count: 0
  ensure
    RecordingStudioPlugins.configuration.hidden_keys = []
  end

  test "widget is omitted without directory view access" do
    stranger = User.create!(
      email: "dashboard-stranger-#{SecureRandom.hex(4)}@example.com",
      password: "Password123!",
      password_confirmation: "Password123!"
    )
    sign_in stranger
    Current.actor = stranger

    get dashboard_path("plugins")

    assert_response :success
    assert_select "[data-dashboard-placement=installable_plugins]", count: 0
    assert_select "[data-dashboard-row=installable_plugins]", count: 0
  end

  private

  def connect_workspace!(provider_key)
    RecordingStudioOauth::OutboundConnection.create!(
      provider_key: provider_key,
      root_recording_id: @root.id,
      connected_by: @admin,
      access_token: "dummy-access-token",
      refresh_token: "dummy-refresh-token",
      status: "active",
      granted_scopes: [ "files.read" ]
    )
  end

  def sign_in_and_switch(user)
    sign_in user
    Current.actor = user
    switch_to_root!(@root)
  end

  def switch_to_root!(root_recording)
    grant_view_on_current_switch_root!(Current.actor)
    patch recording_studio_root_switchable.root_switch_path(scope: "all_workspaces"), params: {
      root_switch: {
        root_recording_id: root_recording.id,
        return_to: dashboard_path("plugins")
      }
    }
    follow_redirect! if response.redirect?
  end
end
