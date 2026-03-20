# frozen_string_literal: true

class LandingController < ActionController::Base
  layout false
  before_action :redirect_to_onboarding_if_needed
  before_action :render_portal_for_custom_domain

  def index
    @brand_name = config_value('INSTALLATION_NAME') || 'Zaapi'
    @installation_name = @brand_name
    @plans = landing_plans
    base = ENV.fetch('FRONTEND_URL', nil).presence || "#{request.protocol}#{request.host_with_port}"
    @signup_url = "#{base}/app/auth/signup"
    @logo = config_value('LOGO') || '/brand-assets/logo.svg'
    @logo_dark = config_value('LOGO_DARK') || '/brand-assets/logo_dark.svg'
    @logo_thumbnail = config_value('LOGO_THUMBNAIL') || '/favicon.ico'
    @terms_url = config_value('TERMS_URL')
    @privacy_url = config_value('PRIVACY_URL')
  end

  private

  def landing_plans
    # Customize plans via InstallationConfig 'LANDING_PLANS' or use defaults
    config = InstallationConfig.find_by(name: 'LANDING_PLANS')&.value
    return default_plans if config.blank?

    config.is_a?(Array) ? config.map(&:with_indifferent_access) : default_plans
  rescue StandardError
    default_plans
  end

  def redirect_to_onboarding_if_needed
    redirect_to '/installation/onboarding' if ::Redis::Alfred.get(::Redis::Alfred::CHATWOOT_INSTALLATION_ONBOARDING)
  end

  def render_portal_for_custom_domain
    domain = request.host
    return if domain == URI.parse(ENV.fetch('FRONTEND_URL', '')).host rescue true

    @portal = Portal.find_by(custom_domain: domain)
    return unless @portal

    @locale = @portal.default_locale
    render 'public/api/v1/portals/show', layout: 'portal', portal: @portal
  end

  def config_value(key)
    GlobalConfig.get_value(key)
  rescue StandardError
    nil
  end

  def default_plans
    [
      {
        id: 'starter',
        name: 'Starter',
        price: '999',
        period: '/เดือน',
        tenants: 1,
        channels: 'Facebook, Instagram',
        features: ['1 Tenant (ธุรกิจ)', 'Facebook & Instagram', 'Web Widget', 'Support ตลอด 24 ชม.']
      },
      {
        id: 'pro',
        name: 'Pro',
        price: '2,499',
        period: '/เดือน',
        tenants: 3,
        channels: 'Facebook, Instagram, TikTok, Google, Email',
        features: ['3 Tenants (ธุรกิจ)', 'Facebook, Instagram, TikTok', 'Google OAuth, Email', 'Web Widget', 'Support พร้อมความสำคัญสูง'],
        popular: true
      },
      {
        id: 'pro_plus',
        name: 'Pro Plus',
        price: '4,999',
        period: '/เดือน',
        tenants: 'Unlimited',
        channels: 'ทุกช่องทาง',
        features: ['Tenants ไม่จำกัด', 'ทุกช่องทาง (รวม WhatsApp, Line, etc.)', 'Web Widget', 'Support แบบส่วนตัว', 'API Access']
      }
    ]
  end
end
