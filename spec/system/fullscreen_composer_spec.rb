# frozen_string_literal: true

RSpec.describe "Fullscreen Composer" do
  let!(:theme) { upload_theme_component }
  fab!(:current_user) { Fabricate(:user, refresh_auto_groups: true) }
  fab!(:post)

  let(:topic_page) { PageObjects::Pages::Topic.new }
  let(:composer) { PageObjects::Components::Composer.new }

  before { sign_in(current_user) }

  it "opens replies in fullscreen on desktop" do
    topic_page.visit_topic(post.topic)
    find(".topic-footer-main-buttons button.create").click

    expect(page).to have_css("#reply-control.fullscreen")
    expect(page).to have_css("html.fullscreen-composer")
  end

  it "opens new topics in fullscreen on desktop by default" do
    visit("/")
    find("#create-topic").click

    expect(page).to have_css("#reply-control.fullscreen")
    expect(page).to have_css("html.fullscreen-composer")
  end

  it "does not open new topics in fullscreen when fullscreen_for_new_topics is disabled" do
    theme.update_setting(:fullscreen_for_new_topics, false)
    theme.save!

    visit("/")
    find("#create-topic").click

    expect(composer).to be_opened
    expect(page).not_to have_css("html.fullscreen-composer")
  end

  it "still opens replies in fullscreen when fullscreen_for_new_topics is disabled" do
    theme.update_setting(:fullscreen_for_new_topics, false)
    theme.save!

    topic_page.visit_topic(post.topic)
    find(".topic-footer-main-buttons button.create").click

    expect(page).to have_css("#reply-control.fullscreen")
    expect(page).to have_css("html.fullscreen-composer")
  end

  it "sets --composer-height to 100vh when full_height_not_fullscreen is enabled" do
    theme.update_setting(:full_height_not_fullscreen, true)
    theme.save!

    topic_page.visit_topic(post.topic)
    topic_page.click_reply_button

    expect(composer).to be_opened
    expect(page).not_to have_css("html.fullscreen-composer")
    expect(
      page.evaluate_script("document.documentElement.style.getPropertyValue('--composer-height')"),
    ).to eq("100vh")
  end

  it "opens new topics in fullscreen via the C shortcut in rich editor mode" do
    current_user.user_option.update!(composition_mode: UserOption.composition_mode_types[:rich])

    visit("/")
    expect(page).to have_css("#create-topic")
    find("body").send_keys("c")

    expect(page).to have_css("#reply-control.fullscreen")
    expect(page).to have_css("#reply-control .ProseMirror")
    expect(page).to have_css("html.fullscreen-composer")
  end
end
