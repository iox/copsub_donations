namespace :stripe do
  # Creates the monthly donation plans which are missing in the CSS Stripe account.
  # Safe to run several times: existing plans are left untouched.
  #
  #   rake stripe:create_monthly_plans           # test mode
  #   LIVE=1 rake stripe:create_monthly_plans    # required when using a live key
  #
  # The Plans API is used because it accepts a custom id, unlike the Prices API.
  # The website sends that id, see StripeController#new_recurring_payment_session
  desc "Create the Mach 4 and Mach 5 monthly plans in Stripe"
  task :create_monthly_plans => :environment do
    api_key = ENV['STRIPE_CSS_API_KEY'].to_s
    if api_key !~ /\A(sk|rk)_test_/ && ENV['LIVE'] != '1'
      abort "STRIPE_CSS_API_KEY is not a test key. Set LIVE=1 to create the plans in the live account."
    end
    Stripe.api_key = api_key

    { 'mach4' => 30, 'mach5' => 50 }.each do |id, dollars|
      begin
        plan = Stripe::Plan.retrieve(id)
        puts "#{id}: already exists"
      rescue Stripe::InvalidRequestError => e
        raise unless e.http_status == 404
        plan = Stripe::Plan.create(
          id: id,
          amount: dollars * 100,
          currency: 'usd',
          interval: 'month',
          product: { name: "Monthly donation Mach #{id[-1]}" }
        )
        puts "#{id}: created"
      end

      puts "  #{plan.amount / 100} #{plan.currency} per #{plan.interval}, active: #{plan.active}, live: #{plan.livemode}"
      unless plan.amount == dollars * 100 && plan.currency == 'usd' && plan.interval == 'month' && plan.active
        abort "#{id} does not match the expected $#{dollars} per month, please check it in Stripe"
      end
    end
  end
end
