# frozen_string_literal: true

require "test_helper"
require "recording_studio_plugins/dashboard/installable_plugins"

class InstallablePluginsWidgetTest < Minitest::Test
  FakePreparation = Struct.new(:state, :data, :message, :truncated, keyword_init: true) do
    def truncated?
      truncated
    end
  end

  def setup
    RecordingStudioPlugins.clear!
    stub_dashboard_preparation
  end

  def teardown
    RecordingStudioPlugins.clear!
    restore_dashboard_preparation
  end

  def test_prepare_returns_connected_plugins_when_every_visible_plugin_is_connected
    register_plugin(:drive, connected: true)
    register_plugin(:dropbox, connected: true, kind: :root)

    result = with_directory_visibility do
      RecordingStudioPlugins::Dashboard::InstallablePlugins.prepare(admin_context, {})
    end

    assert_equal :content, result.state
    assert_nil result.message
    assert_equal %i[drive dropbox], result.data.map(&:key).sort
    assert result.data.all?(&:connected)
  end

  def test_prepare_returns_empty_when_there_are_no_listings
    result = with_directory_visibility do
      RecordingStudioPlugins::Dashboard::InstallablePlugins.prepare(admin_context, {})
    end

    assert_equal :empty, result.state
    assert_equal "recording_studio.plugins.dashboard.empty", result.message
  end

  def test_prepare_returns_empty_when_nothing_is_visible
    result = with_directory_visibility do
      RecordingStudioPlugins::Dashboard::InstallablePlugins.prepare(member_context, {})
    end

    assert_equal :empty, result.state
  end

  def test_prepare_includes_visible_plugins_whether_or_not_they_are_connected
    register_plugin(:drive, connected: false, kind: :root)
    register_plugin(:dropbox, connected: true, kind: :root)
    register_plugin(:chatgpt, connected: false, kind: :user)

    admin_result = with_directory_visibility do
      RecordingStudioPlugins::Dashboard::InstallablePlugins.prepare(admin_context, {})
    end
    member_result = with_directory_visibility do
      RecordingStudioPlugins::Dashboard::InstallablePlugins.prepare(member_context, {})
    end
    admin_cards = admin_result.data
    member_cards = member_result.data
    drive = admin_cards.find { |card| card.key == :drive }
    dropbox = admin_cards.find { |card| card.key == :dropbox }

    assert_equal %i[chatgpt drive dropbox], admin_cards.map(&:key).sort
    assert_equal %i[chatgpt], member_cards.map(&:key)
    assert_equal "sample chatgpt", admin_cards.find { |card| card.key == :chatgpt }.name
    assert_equal "/recording_studio_plugins/", drive.href
    refute drive.external
    refute drive.connected
    assert dropbox.connected
    refute member_cards.first.connected
    refute admin_result.truncated?
    refute member_result.truncated?
  end

  def test_prepare_caps_the_row_and_marks_truncated_when_more_remain
    (RecordingStudioPlugins::Dashboard::InstallablePlugins::CARD_LIMIT + 1).times do |index|
      register_plugin(:"plugin_#{index}", connected: false, kind: :root, position: index)
    end

    result = with_directory_visibility do
      RecordingStudioPlugins::Dashboard::InstallablePlugins.prepare(admin_context, {})
    end

    assert_equal :content, result.state
    assert result.truncated?
    assert_equal RecordingStudioPlugins::Dashboard::InstallablePlugins::CARD_LIMIT, result.data.size
  end

  def test_prepare_is_not_truncated_at_the_card_limit
    RecordingStudioPlugins::Dashboard::InstallablePlugins::CARD_LIMIT.times do |index|
      register_plugin(:"plugin_#{index}", connected: false, kind: :root, position: index)
    end

    result = with_directory_visibility do
      RecordingStudioPlugins::Dashboard::InstallablePlugins.prepare(admin_context, {})
    end

    refute result.truncated?
    assert_equal RecordingStudioPlugins::Dashboard::InstallablePlugins::CARD_LIMIT, result.data.size
  end

  def test_inbound_cards_use_the_directory_connect_href
    RecordingStudioPlugins.register_mcp_client(:chatgpt, setup_url: "https://chatgpt.com", owner: "test")
    cards = with_directory_visibility do
      RecordingStudioPlugins::Dashboard::InstallablePlugins.prepare(member_context, {}).data
    end
    card = cards.find { |item| item.key == :chatgpt }

    assert_equal "https://chatgpt.com", card.href
    assert card.external
  end

  def test_visible_requires_an_actor_and_root
    refute RecordingStudioPlugins::Dashboard::InstallablePlugins.visible?(WidgetContext.new)
    refute RecordingStudioPlugins::Dashboard::InstallablePlugins.visible?(WidgetContext.new(actor: :admin))
    refute RecordingStudioPlugins::Dashboard::InstallablePlugins.visible?(WidgetContext.new(root_recording: :root))
  end

  def test_visible_follows_directory_view_access
    RecordingStudioAccessible.stub(:authorized?, lambda { |actor:, recording:, role:|
      actor == :admin && recording == :root && role == :view
    }) do
      assert RecordingStudioPlugins::Dashboard::InstallablePlugins.visible?(admin_context)
      refute RecordingStudioPlugins::Dashboard::InstallablePlugins.visible?(
        WidgetContext.new(actor: :stranger, root_recording: :root)
      )
    end
  end

  def test_visible_rescues_permission_errors
    RecordingStudioAccessible.stub(:authorized?, ->(**) { raise "boom" }) do
      refute RecordingStudioPlugins::Dashboard::InstallablePlugins.visible?(admin_context)
    end
  end

  def test_row_and_empty_copy_are_i18n_keys
    plugins = RecordingStudioPlugins::Dashboard::InstallablePlugins

    assert_equal "recording_studio.plugins.dashboard.empty", plugins.empty_message
    assert_equal "recording_studio.plugins.dashboard.row_title", plugins.row_title
    assert_equal "recording_studio.plugins.dashboard.show_more", plugins.show_more_label
  end

  def test_widget_card_links_break_out_of_the_turbo_frame
    source = File.read(
      File.expand_path("../lib/recording_studio_plugins/dashboard/installable_plugins/component.rb", __dir__)
    )
    method = source[/\n        def card_attributes\(item\).*?\n        end\n/m]

    harness = Class.new
    harness.class_eval(method)
    internal = card_item(external: false)
    outbound = card_item(external: true, href: "https://chatgpt.com")
    subject = harness.new

    internal_attrs = subject.card_attributes(internal)
    outbound_attrs = subject.card_attributes(outbound)

    assert_equal({ turbo_frame: "_top" }, internal_attrs[:data])
    assert_nil internal_attrs[:target]
    assert_equal({ turbo_frame: "_top" }, outbound_attrs[:data])
    assert_equal "_blank", outbound_attrs[:target]
  end

  def test_listing_exposes_connected_from_status
    listing = listing_for(connected: true)

    assert listing.connected?
    refute listing_for(key: :open, connected: false).connected?
  end

  private

  def stub_dashboard_preparation
    return if defined?(::RecordingStudioDashboard::Preparation) &&
              ::RecordingStudioDashboard::Preparation.respond_to?(:empty)

    @dashboard_stubbed = !defined?(::RecordingStudioDashboard)
    dashboard = defined?(::RecordingStudioDashboard) ? ::RecordingStudioDashboard : Module.new
    Object.const_set(:RecordingStudioDashboard, dashboard) unless defined?(::RecordingStudioDashboard)
    preparation = Module.new
    preparation.define_singleton_method(:empty) do |message: nil|
      FakePreparation.new(state: :empty, data: nil, message: message)
    end
    preparation.define_singleton_method(:content) do |data = nil, truncated: false, **|
      FakePreparation.new(state: :content, data: data, message: nil, truncated: truncated)
    end
    dashboard.const_set(:Preparation, preparation) unless dashboard.const_defined?(:Preparation, false)
  end

  def restore_dashboard_preparation
    return unless @dashboard_stubbed

    Object.send(:remove_const, :RecordingStudioDashboard) if defined?(::RecordingStudioDashboard)
  end

  def card_item(external:, href: "/recording_studio_plugins/")
    RecordingStudioPlugins::Dashboard::InstallablePlugins::CardItem.new(
      key: :sample,
      name: "sample",
      image_url: nil,
      href: href,
      external: external,
      connected: false
    )
  end

  def register_plugin(key, connected:, kind: :user, position: 1)
    RecordingStudioPlugins.register(
      key,
      name: "sample #{key}",
      description: "desc",
      category: :storage,
      icon: "puzzle-piece",
      provider: status_provider(connected),
      position: position,
      owner: "test",
      kind: kind
    )
  end

  def listing_for(connected:, key: :sample)
    register_plugin(key, connected: connected)
    RecordingStudioPlugins::Listing.new(RecordingStudioPlugins.find(key), admin_plugin_context)
  end

  def status_provider(connected)
    status = RecordingStudioPlugins::Status.new(state: (connected ? :connected : nil))
    Class.new do
      define_singleton_method(:status) { |_context| status }
    end
  end

  WidgetContext = Struct.new(:actor, :root_recording, :request, keyword_init: true)

  def admin_context
    WidgetContext.new(actor: :admin, root_recording: :root)
  end

  def member_context
    WidgetContext.new(actor: :member, root_recording: :root)
  end

  def admin_plugin_context
    RecordingStudioPlugins::Context.new(actor: :admin, root_recording: :root)
  end

  def with_directory_visibility(&)
    RecordingStudioPlugins::OauthDirectory.stub(:admin?, ->(context) { context.actor == :admin }, &)
  end
end
