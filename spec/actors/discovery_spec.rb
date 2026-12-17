# frozen_string_literal: true

# The integration example below runs in a clean Ruby process so it can load the
# real LegionIO actor/runner boundary without the lightweight actor doubles used
# by the unit specs in this extension.
require 'open3'
require 'rbconfig'

require 'spec_helper'

RSpec.describe Legion::Extensions::Acp::Actor::Discovery do
  it 'defines a 300 second interval' do
    expect(described_class.time).to eq(300)
  end

  it 'declares discover_agents through the Core runner function accessor' do
    instance = described_class.allocate
    expect(instance.use_runner?).to be(true)
    expect(instance.function).to eq(:discover_agents)
  end

  it 'dispatches through the real Core runner and discovers agents' do
    script = <<~'RUBY'
      require 'legion/logging'
      require 'legion/events'
      require 'legion/context'
      require 'legion/settings'
      require 'legion/extensions/helpers/lex'
      require 'legion/extensions/actors/every'
      require 'legion/runner'
      require 'legion/extensions/acp'
      require 'legion/extensions/acp/runners/acp'
      require 'legion/extensions/acp/actors/discovery'

      Legion::Settings[:client] ||= {}
      Legion::Settings[:client][:name] = 'test-agent'
      $discovered = 0

      Legion::Extensions::Acp::Runners::Acp.define_singleton_method(:discover_agents) do |**_|
        $discovered += 1
        { success: true, agents: [], count: 0 }
      end

      actor = Legion::Extensions::Acp::Actor::Discovery.allocate
      actor.runner

      puts "AGENTS_DISCOVERED=#{$discovered}"
    RUBY

    stdout, stderr, status = Open3.capture3(
      RbConfig.ruby,
      '-Ilib',
      '-rbundler/setup',
      stdin_data: script
    )

    expect(status).to be_success, stderr
    expect(stdout).to include('AGENTS_DISCOVERED=1')
  end
end
