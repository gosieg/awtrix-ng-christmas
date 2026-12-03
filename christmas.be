# @name Christmas
# @desc Animated Christmas tree, snowfall, countdown & holiday humor (52x16 & 32x8)
# @version 1.1
# @config countdown_days number "Countdown days before Dec 25" default=25 min=0 max=60
# @config show_eve_timer bool "Live HH:MM:SS timer on Christmas Eve" default=true
# @config test_mode number "Test mode (0=auto, 1=days, 2=eve, 3=xmas)" default=0 min=0 max=3
# @config always_show bool "Always show (off-season preview)" default=false

class Christmas
  var start_ms
  var show_count
  var jokes
  var current_text
  var text_w
  var is_christmas
  var days_until
  var ornament_colors

  # Interactive Naughty-or-Nice check state (Select opens prompt, Left=Naughty, Right=Nice)
  var check_mode
  var check_stage
  var check_claimed_naughty
  var check_start_ms
  var check_result
  var check_labels
  var check_glyphs
  var check_bg_colors
  var check_fg_colors

  # Config values
  var countdown_days
  var show_eve_timer
  var test_mode
  var always_show

  def init()
    self.start_ms = 0
    self.show_count = 0
    self.is_christmas = false
    self.days_until = -1
    self.current_text = ""
    self.text_w = 0
    self.check_mode = false
    self.check_stage = 0
    self.check_claimed_naughty = false
    self.check_start_ms = 0
    self.check_result = 0

    self.countdown_days = store.get("countdown_days")
    if self.countdown_days == nil self.countdown_days = 25 end

    self.show_eve_timer = store.get("show_eve_timer")
    if self.show_eve_timer == nil self.show_eve_timer = true end

    self.test_mode = store.get("test_mode")
    if self.test_mode == nil self.test_mode = 0 end

    self.always_show = store.get("always_show")
    if self.always_show == nil self.always_show = false end

    # Festive ornament colors
    self.ornament_colors = [
      0xFF2233, # ruby red
      0xFFCC00, # warm gold
      0x22CCFF, # icy cyan
      0xFF44BB, # magenta
      0xFFEEAA, # warm white
      0xFF6611  # tangerine
    ]

    # Christmas Day rotating one-liners
    self.jokes = [
      "MERRY CHRISTMAS! SANTA ATE ALL THE GOOD COOKIES!",
      "HO HO HO! BATTERIES NOT INCLUDED!",
      "UNWRAPPING PRESENTS AT 6 AM. COFFEE REQUIRED.",
      "ALL I WANT FOR CHRISTMAS IS MORE PIXELS!",
      "DEAR SANTA: I CAN EXPLAIN EVERYTHING.",
      "EGGNOG LEVEL: FESTIVE. PINE NEEDLES: EVERYWHERE.",
      "REINDEER PARKING ONLY! VIOLATORS GET COAL!",
      "A CHRISTMAS MIRACLE: EVERY SINGLE LIGHT WORKS!"
    ]

    self.check_labels = [
      "NICE LIST! EXTRA PRESENTS!",
      "SUPER NICE! SANTA APPROVED!",
      "SANTA VIP! EXTRA COOKIES!",
      "TOP OF THE NICE LIST!"
    ]

    # 3x5 pixel bitmaps: Checkmark, Heart, Star, Smiley (all Nice List!)
    self.check_glyphs = [
      ["000", "001", "001", "101", "010"], # Checkmark
      ["000", "101", "111", "111", "010"], # Heart
      ["010", "111", "010", "101", "101"], # Star
      ["101", "101", "000", "101", "010"]  # Smiley
    ]

    self.check_bg_colors = [
      0x0A3A18, # dark green
      0x4A0C24, # dark rose
      0x4A3406, # dark gold
      0x0A2E4A  # dark sky blue
    ]

    self.check_fg_colors = [
      0x44FF77, # bright green
      0xFF5599, # bright pink
      0xFFDD33, # bright gold
      0x66DDFF  # bright cyan
    ]

    self.update_calendar()
    self.pick_message()
  end

  def day_of_year(y, m, d)
    var mdays = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334]
    var doy = mdays[m - 1] + d
    if m > 2 && ((y % 4 == 0 && y % 100 != 0) || (y % 400 == 0))
      doy += 1
    end
    return doy
  end

  def days_in_year(y)
    if (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0)
      return 366
    end
    return 365
  end

  def update_calendar()
    if self.test_mode == 1
      self.is_christmas = false
      self.days_until = 12
      return
    elif self.test_mode == 2
      self.is_christmas = false
      self.days_until = 1
      return
    elif self.test_mode == 3
      self.is_christmas = true
      self.days_until = 0
      return
    end

    var y = year()
    var m = month()
    var d = day()

    var xmas_doy = self.day_of_year(y, 12, 25)
    var today_doy = self.day_of_year(y, m, d)

    if today_doy == xmas_doy
      self.is_christmas = true
      self.days_until = 0
    elif today_doy < xmas_doy
      self.is_christmas = false
      self.days_until = xmas_doy - today_doy
    else
      # Dec 26..31: off-season unless always_show is enabled
      self.is_christmas = false
      if self.always_show
        self.days_until = (self.days_in_year(y) - today_doy) + self.day_of_year(y + 1, 12, 25)
      else
        self.days_until = -1
      end
    end
  end

  def should_show()
    self.update_calendar()
    if self.is_christmas
      return true
    end
    if self.days_until >= 1 && self.days_until <= self.countdown_days
      return true
    end
    return self.always_show
  end

  def pick_message()
    if self.is_christmas
      var line = self.jokes[self.show_count % size(self.jokes)]
      if height() >= 16
        self.current_text = line
      else
        self.current_text = "MERRY XMAS! " + line
      end
    elif self.days_until == 1
      self.current_text = "CHRISTMAS EVE! LEAVE OUT THE COOKIES!"
    elif self.days_until > 1
      self.current_text = str(self.days_until) + " DAYS TIL CHRISTMAS! STAY ON THE NICE LIST!"
    else
      self.current_text = "MERRY CHRISTMAS! ALWAYS A GOOD DAY FOR COOKIES!"
    end
    self.text_w = size(self.current_text) * 4
  end

  def on_show()
    self.update_calendar()
    self.start_ms = now_ms()
    self.check_mode = false
    self.pick_message()
    self.show_count += 1
  end

  # Called ~once per second by AWTRIX NG (even when autoTransition is off / app is pinned)
  def loop()
    var prev_xmas = self.is_christmas
    var prev_days = self.days_until
    self.update_calendar()
    if self.is_christmas != prev_xmas || self.days_until != prev_days
      self.pick_message()
      self.start_ms = now_ms()
    end
  end

  def duration()
    if self.check_mode
      return 60000
    end
    # Countdown mode: 10s static countdown + 10s full-screen animated tree scene
    if !self.is_christmas && self.days_until >= 1
      return 20000
    end
    var scroll_px = self.text_w + width()
    var scroll_ms = scroll_px * 52
    var total = 4400 + scroll_ms + 800
    if total < 10000 total = 10000 end
    if total > 24000 total = 24000 end
    return total
  end

  def on_button(btn)
    if btn == "select"
      if self.check_mode && self.check_stage == 1
        self.check_claimed_naughty = false
        self.check_result = ((now_ms() / 7) + self.show_count) % 4
        self.check_stage = 2
        self.check_start_ms = now_ms()
      else
        self.check_mode = true
        self.check_stage = 1
        self.check_start_ms = now_ms()
      end
      return true
    elif btn == "left" || btn == "right"
      if self.check_mode
        if self.check_stage == 1
          self.check_claimed_naughty = (btn == "left")
          self.check_result = ((now_ms() / 7) + self.show_count) % 4
          self.check_stage = 2
          self.check_start_ms = now_ms()
        elif (now_ms() - self.check_start_ms) > 500
          self.check_mode = false
          self.check_stage = 0
          self.start_ms = now_ms()
        end
      elif !self.is_christmas && self.days_until >= 1
        # Toggle between Countdown (0-10s) and Animated Tree scene (10-20s)
        var el = now_ms() - self.start_ms
        self.start_ms = (el < 10000) ? (now_ms() - 10000) : now_ms()
      else
        var step = (btn == "right") ? 1 : -1
        var n = size(self.jokes)
        self.show_count = (self.show_count + step + n) % n
        self.pick_message()
        self.start_ms = now_ms() - 4400
      end
      return true
    end
    return false
  end

  def light_color(idx, t)
    var phase = ((t / 280) + idx) % size(self.ornament_colors)
    return self.ornament_colors[phase]
  end

  def star_color(t)
    var phase = (t / 180) % 4
    if phase == 0 return 0xFFEE44 end
    if phase == 1 return 0xFFFFFF end
    if phase == 2 return 0xFFCC11 end
    return 0xFFFF99
  end

  def pad2(n)
    if n < 10 return "0" + str(n) end
    return str(n)
  end

  def midnight_remaining_sec()
    var cur = hour() * 3600 + minute() * 60 + second()
    var rem = 86400 - cur
    if rem < 0 return 0 end
    return rem
  end

  # ---------------- 52x16 (Ulanzi TC002) RENDERERS ----------------

  def draw_tree_large(elapsed)
    # Soft falling snow on left & right sky
    var snow_x = [2, 6, 11, 15, 37, 41, 46, 50]
    var snow_spd = [260, 340, 220, 310, 290, 230, 350, 270]
    var snow_off = [0, 5, 11, 3, 8, 13, 2, 9]
    for i : 0 .. 7
      var sy = ((elapsed / snow_spd[i]) + snow_off[i]) % 15
      var drift = (((elapsed / 600) + i) % 3) - 1
      var sx = snow_x[i] + drift
      if sx < 0 sx = 0 end
      if sx > 51 sx = 51 end
      var sc = (i % 2 == 0) ? 0x6699CC : 0x335588
      pixel(sx, sy, sc)
    end

    # Snowy ground baseline (y = 15)
    rect_fill(0, 15, 52, 1, 0x223855)
    rect_fill(3, 15, 7, 1, 0x5577AA)
    rect_fill(40, 15, 9, 1, 0x5577AA)

    # Cute mini snowman on left (x = 7..9, y = 9..14)
    rect_fill(7, 13, 3, 2, 0xCCDDEE)
    rect_fill(7, 11, 3, 2, 0xEEF4FF)
    pixel(8, 10, 0xFFFFFF)
    pixel(9, 11, 0xFF6600) # carrot nose
    rect_fill(7, 9, 3, 1, 0x222233) # hat brim
    pixel(8, 8, 0x222233) # hat top
    pixel(8, 12, 0xDD2222) # red scarf

    # Crescent moon in upper right sky
    pixel(45, 2, 0xFFEE88)
    pixel(44, 3, 0xFFDD66)
    pixel(44, 4, 0xFFDD66)
    pixel(45, 5, 0xFFEE88)

    # Tree trunk (centered at x = 26, y = 13..15)
    rect_fill(25, 13, 3, 3, 0x6E3B14)
    pixel(26, 13, 0x8A4E1D)
    pixel(26, 14, 0x8A4E1D)

    # Layered evergreen foliage (centered at x = 26, y = 2..12)
    var pine_dark = 0x0B4F1A
    var pine_mid  = 0x16802C
    var pine_hi   = 0x24A83E

    # Top tier (y = 2..4)
    pixel(26, 2, pine_hi)
    rect_fill(25, 3, 3, 1, pine_mid)
    rect_fill(24, 4, 5, 1, pine_dark)
    pixel(26, 4, pine_mid)

    # Second tier (y = 5..7)
    rect_fill(24, 5, 5, 1, pine_hi)
    rect_fill(23, 6, 7, 1, pine_mid)
    rect_fill(22, 7, 9, 1, pine_dark)
    rect_fill(24, 7, 5, 1, pine_mid)

    # Third tier (y = 8..10)
    rect_fill(22, 8, 9, 1, pine_hi)
    rect_fill(21, 9, 11, 1, pine_mid)
    rect_fill(20, 10, 13, 1, pine_dark)
    rect_fill(22, 10, 9, 1, pine_mid)

    # Bottom tier (y = 11..12)
    rect_fill(20, 11, 13, 1, pine_hi)
    rect_fill(19, 12, 15, 1, pine_mid)

    # Glowing star on top (x = 26, y = 0..1)
    var st = self.star_color(elapsed)
    pixel(26, 1, st)
    pixel(26, 0, 0xFFAA00)
    if (elapsed / 240) % 2 == 0
      pixel(25, 1, 0x664400)
      pixel(27, 1, 0x664400)
    end

    # Twinkling ornaments on the tree
    var ox = [26, 24, 28, 25, 29, 22, 26, 30, 21, 24, 28, 32]
    var oy = [4,  6,  6,  8,  8,  9,  10, 10, 11, 12, 12, 11]
    for i : 0 .. 11
      var lit_at = 250 + i * 110
      if elapsed >= lit_at
        var blink = ((elapsed / 320) + i * 3) % 5
        if blink != 0
          pixel(ox[i], oy[i], self.light_color(i, elapsed))
        else
          pixel(ox[i], oy[i], 0xFFFFFF)
        end
      end
    end

    # Wrapped presents flanking the trunk
    # Left gift: red with gold ribbon (x = 19..22, y = 13..15)
    rect_fill(19, 13, 4, 3, 0xCC1824)
    rect_fill(20, 13, 1, 3, 0xFFCC22)
    rect_fill(19, 14, 4, 1, 0xFFCC22)

    # Right gift: blue with white ribbon (x = 30..33, y = 13..15)
    rect_fill(30, 13, 4, 3, 0x1A66DD)
    rect_fill(31, 13, 1, 3, 0xFFFFFF)
    rect_fill(30, 14, 4, 1, 0xFFFFFF)

    # Small purple gift on far right (x = 35..37, y = 14..15)
    rect_fill(35, 14, 3, 2, 0x9933DD)
    pixel(36, 14, 0xFFEE44)
    pixel(36, 15, 0xFFEE44)
  end

  def draw_mini_tree_large(t, ox, oy)
    # Pulsing star (centered at ox + 4)
    var st = self.star_color(t)
    pixel(ox + 4, oy, st)
    if (t / 300) % 2 == 0
      pixel(ox + 3, oy, 0x553300)
      pixel(ox + 5, oy, 0x553300)
    end

    # Foliage (y = oy+1 .. oy+10)
    pixel(ox + 4, oy + 1, 0x22AA3A)
    rect_fill(ox + 3, oy + 2, 3, 1, 0x18882E)
    rect_fill(ox + 2, oy + 3, 5, 1, 0x106622)

    rect_fill(ox + 3, oy + 4, 3, 1, 0x22AA3A)
    rect_fill(ox + 2, oy + 5, 5, 1, 0x18882E)
    rect_fill(ox + 1, oy + 6, 7, 1, 0x106622)

    rect_fill(ox + 2, oy + 7, 5, 1, 0x22AA3A)
    rect_fill(ox + 1, oy + 8, 7, 1, 0x18882E)
    rect_fill(ox,     oy + 9, 9, 1, 0x106622)
    rect_fill(ox + 1, oy + 10, 7, 1, 0x0B4F1A)

    # Trunk
    rect_fill(ox + 3, oy + 11, 3, 3, 0x7A4216)

    # Twinkling ornaments
    pixel(ox + 4, oy + 3, self.light_color(0, t))
    pixel(ox + 2, oy + 6, self.light_color(1, t))
    pixel(ox + 6, oy + 6, self.light_color(2, t))
    pixel(ox + 4, oy + 8, self.light_color(3, t))
    pixel(ox + 1, oy + 9, self.light_color(4, t))
    pixel(ox + 7, oy + 9, self.light_color(5, t))

    # Tiny falling snowflake in corner of left panel
    var sy = (t / 320) % 14
    pixel(ox + ((sy % 2 == 0) ? 0 : 8), oy + sy, 0x4477AA)
  end

  def draw_glyph_2x(idx, ox, oy, col)
    var g = self.check_glyphs[idx]
    for r : 0 .. 4
      var row_str = g[r]
      for c : 0 .. 2
        if row_str[c] == "1"
          rect_fill(ox + c * 2, oy + r * 2, 2, 2, col)
        end
      end
    end
  end

  def draw_phase2_large(scroll_t)
    var scroll_x = width() - (scroll_t / 52)
    var txt_col = (self.show_count % 2 == 0) ? 0xFFCC33 : 0x44EE77

    # Bottom-right scrolling holiday humor (y = 14 baseline)
    text(scroll_x, 14, self.current_text, txt_col)

    # Mask left panel (x = 0..12) so scrolling text never collides with tree
    rect_fill(0, 0, 13, 16, 0x000000)

    # Subtle festive divider
    rect_fill(12, 1, 1, 14, 0x103318)

    # Left panel: animated mini tree
    self.draw_mini_tree_large(scroll_t, 1, 1)

    # Top-right header: DEC 25 + twinkling fairy lights
    if self.is_christmas
      text(14, 6, "DEC 25", 0xFF4444)
      for i : 0 .. 5
        var px = 40 + i * 2
        pixel(px, 2, 0x185524)
        pixel(px, 3, self.light_color(i, scroll_t))
        pixel(px, 4, self.light_color(i + 2, scroll_t))
      end
    else
      text(14, 6, "CHRISTMAS", 0x44EE77)
    end
  end

  def draw_check_game_large()
    var dt = now_ms() - self.check_start_ms
    if self.check_stage == 1
      if dt >= 12000
        self.check_mode = false
        self.check_stage = 0
        self.start_ms = now_ms()
        return
      end
      var p = (dt / 400) % 2
      text(1, 6, "<COAL", p == 0 ? 0xFF4444 : 0xAA2222)
      var nw = text_ink_width("NICE>")
      text(52 - nw - 1, 6, "NICE>", p == 1 ? 0x44EE77 : 0x229944)
      var sub = "BEEN GOOD?"
      text((52 - text_ink_width(sub)) / 2, 14, sub, 0xFFCC33)
      return
    end

    if dt < 1200
      # Animated gift-box scanner before reveal
      var wobble = ((dt / 60) % 5) - 2
      var gx = 21 + wobble
      rect_fill(gx, 3, 10, 10, 0xCC1824)
      rect_fill(gx + 4, 3, 2, 10, 0xFFCC22)
      rect_fill(gx, 7, 10, 2, 0xFFCC22)
      # Bow on top
      pixel(gx + 3, 2, 0xFFEE44)
      pixel(gx + 6, 2, 0xFFEE44)
      rect_fill(gx + 4, 2, 2, 1, 0xFFCC22)
    else
      var msg = self.check_claimed_naughty
        ? "NICE TRY! SANTA STILL PUT YOU ON THE NICE LIST!"
        : self.check_labels[self.check_result]
      var mw = text_ink_width(msg)
      var st = dt - 1200
      var scroll_done = (mw + width() + 8) * 50
      var sx = width() - (st / 50)
      text(sx, 14, msg, self.check_fg_colors[self.check_result])

      # Mask left panel & draw 2x result badge
      rect_fill(0, 0, 13, 16, 0x000000)
      rect_fill(1, 1, 10, 14, self.check_bg_colors[self.check_result])
      self.draw_glyph_2x(self.check_result, 3, 3, self.check_fg_colors[self.check_result])

      text(14, 6, self.check_claimed_naughty ? "PLOT TWIST" : "NICE LIST", 0xFFCC33)

      if st >= scroll_done
        self.check_mode = false
        self.check_stage = 0
        self.start_ms = now_ms()
      end
    end
  end

  def draw_countdown_large(t)
    # Left panel: animated mini tree + subtle divider at x = 11
    self.draw_mini_tree_large(t, 1, 1)
    rect_fill(11, 1, 1, 14, 0x103318)

    # Right panel (x = 13..51, 39px wide): static, centered, no scrolling
    var top_line = ""
    var bot_line = "CHRISTMAS"
    if self.days_until == 1 && self.show_eve_timer
      var rem = self.midnight_remaining_sec()
      if rem == 0 && self.test_mode == 0
        # Midnight reached! Seamlessly transition into Christmas Day
        self.update_calendar()
        self.pick_message()
        self.start_ms = now_ms()
        return
      end
      var rh = rem / 3600
      var rm = (rem % 3600) / 60
      var rs = rem % 60
      var timer_str = self.pad2(rh) + ":" + self.pad2(rm) + ":" + self.pad2(rs)
      if text_ink_width(timer_str + " TO") <= 39
        top_line = timer_str + " TO"
      else
        top_line = timer_str
        bot_line = "TO XMAS"
      end
    elif self.days_until == 1
      top_line = "1 DAY TO"
    else
      var cand = str(self.days_until) + " DAYS TO"
      if text_ink_width(cand) <= 39
        top_line = cand
      else
        top_line = str(self.days_until) + " DAYS"
        bot_line = "TO XMAS"
      end
    end

    var top_x = 13 + (39 - text_ink_width(top_line)) / 2
    var bot_x = 13 + (39 - text_ink_width(bot_line)) / 2
    if top_x < 13 top_x = 13 end
    if bot_x < 13 bot_x = 13 end

    text(top_x, 6, top_line, 0xFFCC33)
    text(bot_x, 14, bot_line, 0xFF3344)
  end

  # ---------------- 32x8 (Ulanzi TC001) FALLBACK RENDERERS ----------------

  def draw_tree_small(elapsed)
    # Twinkling snow at edges
    var s1 = (elapsed / 260) % 8
    var s2 = ((elapsed / 320) + 4) % 8
    pixel(2, s1, 0x4477AA)
    pixel(29, s2, 0x4477AA)
    pixel(6, (s2 + 2) % 8, 0x224466)
    pixel(25, (s1 + 5) % 8, 0x224466)

    # Tree centered at x = 16
    pixel(16, 0, self.star_color(elapsed))
    pixel(16, 1, 0x22AA3A)
    rect_fill(15, 2, 3, 1, 0x18882E)
    rect_fill(14, 3, 5, 1, 0x106622)
    rect_fill(13, 4, 7, 1, 0x18882E)
    rect_fill(12, 5, 9, 1, 0x106622)
    rect_fill(11, 6, 11, 1, 0x0B4F1A)
    rect_fill(15, 7, 3, 1, 0x7A4216)

    # Twinkling ornaments
    var ox = [16, 14, 18, 13, 16, 19]
    var oy = [2,  4,  4,  6,  5,  6]
    for i : 0 .. 5
      if elapsed >= 250 + i * 140
        pixel(ox[i], oy[i], self.light_color(i, elapsed))
      end
    end

    # Tiny presents
    rect_fill(8, 6, 2, 2, 0xCC1824)
    pixel(8, 6, 0xFFCC22)
    rect_fill(23, 6, 2, 2, 0x1A66DD)
    pixel(24, 6, 0xFFFFFF)
  end

  def draw_mini_tree_small(t)
    pixel(3, 0, self.star_color(t))
    pixel(3, 1, 0x22AA3A)
    rect_fill(2, 2, 3, 1, 0x18882E)
    rect_fill(1, 3, 5, 1, 0x106622)
    rect_fill(1, 4, 5, 1, 0x18882E)
    rect_fill(0, 5, 7, 1, 0x0B4F1A)
    pixel(3, 6, 0x7A4216)
    pixel(3, 7, 0x7A4216)
    # Ornaments
    pixel(3, 2, self.light_color(0, t))
    pixel(2, 4, self.light_color(1, t))
    pixel(5, 5, self.light_color(2, t))
  end

  def draw_glyph_small(idx, ox, oy, col)
    var g = self.check_glyphs[idx]
    for r : 0 .. 4
      var row_str = g[r]
      for c : 0 .. 2
        if row_str[c] == "1"
          pixel(ox + c, oy + r, col)
        end
      end
    end
  end

  def draw_check_game_small()
    var dt = now_ms() - self.check_start_ms
    if self.check_stage == 1
      if dt >= 12000
        self.check_mode = false
        self.check_stage = 0
        self.start_ms = now_ms()
        return
      end
      var q = "<COAL  OR  NICE>"
      var total_w = text_ink_width(q) + 32 + 10
      var sx = 32 - ((dt / 50) % total_w)
      text(sx, 6, q, 0xFFCC33)
      return
    end

    if dt < 1200
      var wobble = ((dt / 60) % 3) - 1
      var cx = 13 + wobble
      rect_fill(cx, 1, 6, 6, 0xCC1824)
      rect_fill(cx + 2, 1, 2, 6, 0xFFCC22)
      rect_fill(cx, 3, 6, 2, 0xFFCC22)
    else
      var msg = self.check_claimed_naughty
        ? "NICE TRY! STILL ON THE NICE LIST!"
        : self.check_labels[self.check_result]
      var mw = text_ink_width(msg)
      var st = dt - 1200
      var scroll_done = (mw + 32 + 8) * 55
      var sx = 32 - (st / 55)
      text(sx, 6, msg, self.check_fg_colors[self.check_result])
      rect_fill(0, 0, 9, 8, 0x000000)
      rect_fill(1, 0, 7, 8, self.check_bg_colors[self.check_result])
      self.draw_glyph_small(self.check_result, 3, 1, self.check_fg_colors[self.check_result])
      if st >= scroll_done
        self.check_mode = false
        self.check_stage = 0
        self.start_ms = now_ms()
      end
    end
  end

  def draw_countdown_small(t)
    self.draw_mini_tree_small(t)
    var msg = ""
    if self.days_until == 1 && self.show_eve_timer
      var rem = self.midnight_remaining_sec()
      if rem == 0 && self.test_mode == 0
        self.update_calendar()
        self.pick_message()
        self.start_ms = now_ms()
        return
      end
      var rh = rem / 3600
      var rm = (rem % 3600) / 60
      msg = self.pad2(rh) + ":" + self.pad2(rm)
    elif self.days_until == 1
      msg = "1 DAY"
    elif self.days_until < 100
      msg = str(self.days_until) + " DAYS"
    else
      msg = str(self.days_until) + "D"
    end
    var tx = 9 + (23 - text_ink_width(msg)) / 2
    if tx < 9 tx = 9 end
    text(tx, 6, msg, 0xFFCC33)
  end

  def draw()
    clear()
    var is_large = (width() >= 48 && height() >= 16)

    if self.check_mode
      if is_large
        self.draw_check_game_large()
      else
        self.draw_check_game_small()
      end
      return
    end

    var elapsed = now_ms() - self.start_ms

    # Countdown mode (before Dec 25): cycle 10s static countdown <-> 10s animated tree scene
    if !self.is_christmas && self.days_until >= 1
      if (elapsed / 10000) % 2 == 0
        if is_large
          self.draw_countdown_large(elapsed)
        else
          self.draw_countdown_small(elapsed)
        end
      else
        if is_large
          self.draw_tree_large(elapsed % 10000)
        else
          self.draw_tree_small(elapsed % 10000)
        end
      end
      return
    end

    if elapsed < 4400
      if is_large
        self.draw_tree_large(elapsed)
      else
        self.draw_tree_small(elapsed)
      end
      return
    end

    var scroll_t = elapsed - 4400
    var scroll_done_ms = (self.text_w + width() + 16) * 52
    if scroll_t >= scroll_done_ms
      # Loop cleanly when app stays pinned on screen (autoTransition: false)
      self.show_count += 1
      self.pick_message()
      self.start_ms = now_ms()
      return
    end

    if is_large
      self.draw_phase2_large(scroll_t)
    else
      var scroll_x = 32 - (scroll_t / 55)
      var txt_col = (self.show_count % 2 == 0) ? 0xFFCC33 : 0x44EE77
      text(scroll_x, 6, self.current_text, txt_col)
      rect_fill(0, 0, 9, 8, 0x000000)
      self.draw_mini_tree_small(scroll_t)
    end
  end
end

return Christmas()
