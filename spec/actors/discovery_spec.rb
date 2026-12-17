# frozen_string_literal: true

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
end
