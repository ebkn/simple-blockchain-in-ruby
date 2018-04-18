require 'digest/sha2'
require 'json'
require_relative 'block'

class BlockChain
  attr_reader :blocks

  def initialize
    @blocks = []
    @blocks << BlockChain.get_genesis_block
  end

  def get_latest_block
    @blocks.last
  end

  def generate_next_block(data)
    previous_block = get_latest_block
    next_index = previous_block.index + 1
    next_timestamp = Time.now.to_i

    Block.new(
      index: next_index,
      previous_hash: previous_block.hash,
      timestamp: next_timestamp,
      data: data
    )
  end

  def is_valid_new_block?(new_block, previous_block)
    if previous_block.index + 1 != new_block.index
      puts '-' * 20
      puts 'invalid index'
      puts '-' * 20
      return false
    elsif previous_block.hash != new_block.previous_hash
      puts '-' * 20
      puts 'invalid hash: previous hash'
      puts '-' * 20
      return false
    elsif calculate_hash_for_block(new_block) != new_block.hash
      puts '-' * 20
      puts 'invalid hash: hash'
      puts '-' * 20
      return false
    end
    true
  end

  def add_block(new_block)
    @blocks << new_block if is_valid_new_block?(new_block, get_latest_block)
  end

  def size
    @blocks.size
  end

  private

  def calculate_hash_for_block(block)
    Digest::SHA256.hexdigest({
      index: block.index,
      previous_hash: block.previous_hash,
      timestamp: block.timestamp,
      data: block.data
    }.to_json)
  end

  class << self
    def is_valid_chain?(block_chain_to_validate)
      return false if block_chain_to_validate.blocks[0] != BlockChain.get_genesis_block

      tmp_blocks = block_chain_to_validate.blocks
      block_chain_to_validate.blocks[1..-1].each.with_index(1) do |block, i|
        return false unless block_chain_to_validate.is_valid_new_block?(block, tmp_blocks[i])
        tmp_blocks << block
      end
    end

    def get_genesis_block
      Block.genesis_block
    end
  end
end
