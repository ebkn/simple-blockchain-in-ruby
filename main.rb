require_relative 'lib/block_chain'
require_relative 'lib/miner'

$receive_block_chain = BlockChain.new

def create_miner(args)
  Thread.new {
    miner = Miner.new(args)
    3.times do
      sleep 1
      miner.accept($receive_block_chain)
      [1, 2, 3].sample.times { miner.add_new_block }
      broadcast(miner)
    end
  }
end

def broadcast(miner)
  puts "#{miner.name} broadcasted"
  $receive_block_chain = miner.block_chain
end

def main
  puts 'start'
  puts '-' * 20

  th1 = create_miner(name: 'miner1')
  th2 = create_miner(name: 'miner2')
  th3 = create_miner(name: 'miner3')

  [th1, th2, th3].map(&:join)

  puts '-' * 20
  puts 'block chain result'
  puts '-' * 20

  $receive_block_chain.blocks.each do |block|
    puts block.data
  end
end

main
