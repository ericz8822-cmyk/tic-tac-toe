# frozen_string_literal: true

require_relative '../board'
describe Board do # rubocop:disable Metrics/BlockLength
  subject(:game) { described_class.new }
  describe '#show' do
    context 'when the board is empty' do
      it 'return correct' do
        game.instance_variable_set(:@board, [[' ', ' ', ' '], [' ', ' ', ' '], [' ', ' ', ' ']])
        expect(game.show).to eql("   |   |   \n---+---+---\n   |   |   \n---+---+---\n   |   |   \n")
      end
    end
    context 'when there are pieces on the board' do
      it 'return correct' do
        game.instance_variable_set(:@board, [['x', ' ', ' '], [' ', 'o', ' '], ['x', ' ', 'o']])
        expect(game.show).to eql(" x |   |   \n---+---+---\n   | o |   \n---+---+---\n x |   | o \n")
      end
    end
  end

  describe '#play' do
    context 'when the board is empty' do
      before do
        allow(game).to receive(:call_for_move).and_return([1, 1])
      end
      it 'change board correctly' do
        game.instance_variable_set(:@board, [[' ', ' ', ' '], [' ', ' ', ' '], [' ', ' ', ' ']])
        game.play(1)
        expect(game.instance_variable_get(:@board)).to eql([['x', ' ', ' '], [' ', ' ', ' '], [' ', ' ', ' ']])
      end
    end
    context 'when the board is nonempty' do
      before do
        allow(game).to receive(:call_for_move).and_return([3, 3])
      end
      it 'change board correctly when round is even' do
        game.instance_variable_set(:@board, [[' ', 'x', ' '], [' ', 'o', ' '], ['x', ' ', ' ']])

        game.play(4)
        expect(game.instance_variable_get(:@board)).to eql([[' ', 'x', ' '], [' ', 'o', ' '], ['x', ' ', 'o']])
      end
      it 'change board correctly when round is odd' do
        game.instance_variable_set(:@board, [[' ', 'x', ' '], [' ', 'o', ' '], ['x', 'o', ' ']])
        game.play(5)
        expect(game.instance_variable_get(:@board)).to eql([[' ', 'x', ' '], [' ', 'o', ' '], ['x', 'o', 'x']])
      end
    end
  end
  describe '#judge' do # rubocop:disable Metrics/BlockLength
    before(:each) do
      game.instance_variable_set(:@player1_stats, 1)
      game.instance_variable_set(:@player2_stats, 2)
      game.instance_variable_set(:@round_ended, false)
    end
    context 'when it is not end of the game' do
      it 'does nothing' do
        game.instance_variable_set(:@board, [['x', 'x', ' '], [' ', 'o', ' '], ['o', ' ', ' ']])
        game.instance_variable_set(:@move_existed, [[1, 1], [2, 2], [1, 2], [3, 1]])
        round = 4
        game.judge(round)
        expect(game.instance_variable_get(:@player1_stats)).to eq(1)
        expect(game.instance_variable_get(:@player2_stats)).to eq(2)
        expect(game.instance_variable_get(:@round_ended)).to eq(false)
        expect(game.instance_variable_get(:@board)).to eq([['x', 'x', ' '], [' ', 'o', ' '], ['o', ' ', ' ']])
        expect(game.instance_variable_get(:@move_existed)).to eq([[1, 1], [2, 2], [1, 2], [3, 1]])
      end
    end
    context 'when player1 wins by filling a row' do
      it 'clears everything and add player1_stats by 1' do
        game.instance_variable_set(:@board, [['x', 'x', 'x'], [' ', 'o', ' '], ['o', ' ', ' ']])
        game.instance_variable_set(:@move_existed, [[1, 1], [2, 2], [1, 2], [3, 1], [1, 3]])
        round = 5
        game.judge(round)
        expect(game.instance_variable_get(:@player1_stats)).to eq(2)
        expect(game.instance_variable_get(:@player2_stats)).to eq(2)
        expect(game.instance_variable_get(:@round_ended)).to eq(true)
        expect(game.instance_variable_get(:@board)).to eq([[' ', ' ', ' '], [' ', ' ', ' '], [' ', ' ', ' ']])
        expect(game.instance_variable_get(:@move_existed)).to eq([])
      end
    end
    context 'when player2 wins by filling a column' do
      it 'clears everything and add player2_stats by 1' do
        game.instance_variable_set(:@board, [['o', 'x', 'x'], ['o', 'x', ' '], ['o', ' ', ' ']])
        game.instance_variable_set(:@move_existed, [[2, 2], [1, 1], [1, 2], [2, 1], [1, 3], [3, 1]])
        round = 6
        game.judge(round)
        expect(game.instance_variable_get(:@player1_stats)).to eq(1)
        expect(game.instance_variable_get(:@player2_stats)).to eq(3)
        expect(game.instance_variable_get(:@board)).to eq([[' ', ' ', ' '], [' ', ' ', ' '], [' ', ' ', ' ']])
        expect(game.instance_variable_get(:@move_existed)).to eq([])
        expect(game.instance_variable_get(:@round_ended)).to eq(true)
      end
    end
    context 'when player2 wins by filling a diagonal' do
      it 'clears everything and add player2_stats by 1' do
        game.instance_variable_set(:@board, [['o', 'x', 'x'], ['o', 'o', 'x'], ['x', ' ', 'o']])
        game.instance_variable_set(:@move_existed, [[2, 2], [1, 1], [1, 2], [2, 1], [1, 3], [3, 1]])
        round = 8
        game.judge(round)
        expect(game.instance_variable_get(:@player1_stats)).to eq(1)
        expect(game.instance_variable_get(:@player2_stats)).to eq(3)
        expect(game.instance_variable_get(:@board)).to eq([[' ', ' ', ' '], [' ', ' ', ' '], [' ', ' ', ' ']])
        expect(game.instance_variable_get(:@move_existed)).to eq([])
        expect(game.instance_variable_get(:@round_ended)).to eq(true)
      end
    end
  end
  describe '#call_for_move' do
    context 'when accepting two invalid steps in the beginning' do
      before do
        allow(game).to receive(:gets).and_return(". 13\n", "  4, 1\n", "  3,2.  \n")
      end
      it 'return the correct move' do
        first_message = 'Please enter your move, with row first and col second. (Ex. \'1,3\')'
        second_message = 'Please enter a valid move'
        expect(game).to receive(:puts).with(first_message).once
        expect(game).to receive(:puts).with(second_message).twice
        expect(game.call_for_move).to eq([3, 2])
      end
    end
    context 'when accepting two steps overlapping previous moves and one invalid step' do
      before do
        game.instance_variable_set(:@board, [['x', 'x', 'x'], [' ', 'o', ' '], ['o', ' ', ' ']])
        game.instance_variable_set(:@move_existed, [[1, 1], [2, 2], [1, 2], [3, 1], [1, 3]])
        allow(game).to receive(:gets).and_return("1, 1\n", "2, 2\n", "4, 0\n", "2, 3\n")
      end
      it 'return the correct move' do
        first_message = 'Please enter your move, with row first and col second. (Ex. \'1,3\')'
        second_message = 'Please enter a valid move'
        expect(game).to receive(:puts).with(first_message).once
        expect(game).to receive(:puts).with(second_message).exactly(3).times
        expect(game.call_for_move).to eq([2, 3])
      end
    end
  end
end
