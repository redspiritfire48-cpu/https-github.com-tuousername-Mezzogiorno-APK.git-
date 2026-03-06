"""
MEZZOGIORNO - Solitario Napoletano per Android (Kivy)
Versione: 1.0
"""

from kivy.app import App
from kivy.uix.boxlayout import BoxLayout
from kivy.uix.gridlayout import GridLayout
from kivy.uix.button import Button
from kivy.uix.label import Label
from kivy.graphics import Color, Rectangle
from kivy.core.window import Window
import random

# Impostazioni finestra
Window.size = (400, 800)
Window.clearcolor = (0.05, 0.37, 0.19, 1)  # Verde casinò

class Suit:
    COPPE = ("∪", (0.86, 0.08, 0.24))      # Rosso
    DENARI = ("○", (0.86, 0.65, 0.13))     # Oro
    SPADE = ("†", (0, 0, 0.5))              # Blu navy
    BASTONI = ("▌", (0.55, 0.27, 0.07))    # Marrone

SUITS = [Suit.COPPE, Suit.DENARI, Suit.SPADE, Suit.BASTONI]

class Card:
    def __init__(self, value, suit):
        self.value = value
        self.suit = suit
    
    def __repr__(self):
        return f"{self.value}{self.suit[0]}"
    
    def get_display_value(self):
        return "RE" if self.value == 10 else str(self.value)

class MezzogiornoGame:
    def __init__(self):
        self.board = []
        self.hand = []
        self.deck_remaining = []
        self.current_level = 1
        self.combinations = 100
        self.game_over = False
        self.create_deck()
        self.new_game()
    
    def create_deck(self):
        deck = []
        for suit in SUITS:
            for value in range(1, 11):
                deck.append(Card(value, suit))
        random.shuffle(deck)
        return deck
    
    def new_game(self):
        deck = self.create_deck()
        
        # Tavolo 4x10
        self.board = []
        idx = 0
        for row in range(4):
            board_row = []
            for col in range(10):
                board_row.append(deck[idx])
                idx += 1
            self.board.append(board_row)
        
        # Carte in mano
        self.deck_remaining = deck[36:]
        self.hand = []
        if len(self.deck_remaining) >= 4:
            for _ in range(4):
                idx = random.randint(0, len(self.deck_remaining) - 1)
                self.hand.append(self.deck_remaining.pop(idx))
        else:
            self.hand = self.deck_remaining[:]
            self.deck_remaining = []
        
        self.combinations = 100 - (self.current_level * 10)
        self.game_over = False

class MezzogiornoApp(App):
    def build(self):
        self.game = MezzogiornoGame()
        self.selected_hand_idx = -1
        
        main_layout = BoxLayout(orientation='vertical', padding=10, spacing=10)
        
        # Titolo
        with main_layout.canvas.before:
            Color(0.05, 0.37, 0.19, 1)
            self.bg_rect = Rectangle(size=main_layout.size, pos=main_layout.pos)
        main_layout.bind(size=self._update_bg, pos=self._update_bg)
        
        title = Label(
            text='🎰 MEZZOGIORNO 🎰',
            size_hint_y=0.1,
            font_size='28sp',
            color=(1, 0.84, 0, 1),  # Gold
            bold=True
        )
        main_layout.add_widget(title)
        
        # Pulsanti toolbar
        button_layout = BoxLayout(size_hint_y=0.08, spacing=5)
        
        btn_new = Button(text='🆕 NUOVO', font_size='10sp')
        btn_new.bind(on_press=self.new_game)
        button_layout.add_widget(btn_new)
        
        btn_reshuffle = Button(text='🔀 PESCA', font_size='10sp')
        btn_reshuffle.bind(on_press=self.reshuffle)
        button_layout.add_widget(btn_reshuffle)
        
        btn_prev = Button(text='⬅️ PREC', font_size='10sp')
        btn_prev.bind(on_press=self.prev_level)
        button_layout.add_widget(btn_prev)
        
        btn_next = Button(text='SUCC ➡️', font_size='10sp')
        btn_next.bind(on_press=self.next_level)
        button_layout.add_widget(btn_next)
        
        main_layout.add_widget(button_layout)
        
        # Info
        info_layout = BoxLayout(size_hint_y=0.06, spacing=10)
        self.level_label = Label(text='LV: 1', font_size='12sp', color=(0, 1, 0, 1))
        self.comb_label = Label(text='100 COMB', font_size='12sp', color=(1, 0.84, 0, 1))
        info_layout.add_widget(self.level_label)
        info_layout.add_widget(self.comb_label)
        main_layout.add_widget(info_layout)
        
        # Tavolo
        self.board_buttons = []
        board_layout = GridLayout(cols=10, rows=4, size_hint_y=0.5, spacing=2)
        
        for row in range(4):
            row_buttons = []
            for col in range(10):
                btn = Button(font_size='8sp')
                btn.bind(on_press=lambda x, r=row, c=col: self.on_board_click(r, c))
                board_layout.add_widget(btn)
                row_buttons.append(btn)
            self.board_buttons.append(row_buttons)
        
        main_layout.add_widget(board_layout)
        
        # Mano
        hand_label = Label(text='🎴 MANO:', size_hint_y=0.04, font_size='12sp', color=(1, 0.84, 0, 1))
        main_layout.add_widget(hand_label)
        
        self.hand_buttons = []
        hand_layout = BoxLayout(size_hint_y=0.1, spacing=5)
        
        for i in range(4):
            btn = Button(font_size='10sp')
            btn.bind(on_press=lambda x, idx=i: self.on_hand_click(idx))
            hand_layout.add_widget(btn)
            self.hand_buttons.append(btn)
        
        main_layout.add_widget(hand_layout)
        
        # Status
        self.status_label = Label(
            text='🎮 NUOVO GIOCO',
            size_hint_y=0.06,
            font_size='12sp',
            color=(1, 0.84, 0, 1)
        )
        main_layout.add_widget(self.status_label)
        
        self.update_display()
        return main_layout
    
    def _update_bg(self, instance, value):
        self.bg_rect.pos = instance.pos
        self.bg_rect.size = instance.size
    
    def update_display(self):
        # Tavolo
        for row in range(4):
            for col in range(10):
                card = self.game.board[row][col]
                btn = self.board_buttons[row][col]
                btn.text = f"{card.get_display_value()}\n{card.suit[0]}"
                btn.background_color = (*card.suit[1], 0.3)
        
        # Mano
        for i in range(4):
            btn = self.hand_buttons[i]
            if i < len(self.game.hand):
                card = self.game.hand[i]
                btn.text = f"{card.get_display_value()}\n{card.suit[0]}"
                color = card.suit[1]
                if i == self.selected_hand_idx:
                    btn.background_color = (1, 0.84, 0, 1)
                else:
                    btn.background_color = (*color, 0.5)
            else:
                btn.text = "---"
                btn.disabled = True
        
        # Info
        self.level_label.text = f"LV: {self.game.current_level}"
        self.comb_label.text = f"{self.game.combinations} COMB"
        self.status_label.text = f"Mazzo: {len(self.game.deck_remaining)}"
    
    def on_board_click(self, row, col):
        if self.selected_hand_idx >= 0 and self.selected_hand_idx < len(self.game.hand):
            # Scambia
            board_card = self.game.board[row][col]
            hand_card = self.game.hand[self.selected_hand_idx]
            self.game.board[row][col] = hand_card
            self.game.hand[self.selected_hand_idx] = board_card
            self.selected_hand_idx = -1
            self.update_display()
    
    def on_hand_click(self, idx):
        self.selected_hand_idx = -1 if self.selected_hand_idx == idx else idx
        self.update_display()
    
    def new_game(self, instance=None):
        self.game.new_game()
        self.selected_hand_idx = -1
        self.update_display()
    
    def reshuffle(self, instance=None):
        if len(self.game.deck_remaining) > 0:
            self.game.hand = []
            if len(self.game.deck_remaining) >= 4:
                for _ in range(4):
                    idx = random.randint(0, len(self.game.deck_remaining) - 1)
                    self.game.hand.append(self.game.deck_remaining.pop(idx))
            else:
                self.game.hand = self.game.deck_remaining[:]
                self.game.deck_remaining = []
            self.selected_hand_idx = -1
            self.update_display()
    
    def prev_level(self, instance=None):
        if self.game.current_level > 1:
            self.game.current_level -= 1
            self.game.new_game()
            self.selected_hand_idx = -1
            self.update_display()
    
    def next_level(self, instance=None):
        if self.game.current_level < 10:
            self.game.current_level += 1
            self.game.new_game()
            self.selected_hand_idx = -1
            self.update_display()

if __name__ == '__main__':
    MezzogiornoApp().run()
