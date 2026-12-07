-- イベントリマインド(開催日前日にイベントチャンネルへ通知する)
-- reminder_time: ギルドごとの送信時刻(JST)。NULL は既定値 12:00 として扱う
ALTER TABLE guild_settings ADD COLUMN reminder_time TIME;

-- reminded_for_date: どの開催日に対してリマインド済みか。
-- 開催日が変更されると値が一致しなくなり、新しい開催日の前日に再度通知される
ALTER TABLE events ADD COLUMN reminded_for_date DATE;
