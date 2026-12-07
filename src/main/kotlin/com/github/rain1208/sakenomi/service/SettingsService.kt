package com.github.rain1208.sakenomi.service

import com.github.rain1208.sakenomi.domain.GuildSettings
import com.github.rain1208.sakenomi.domain.ServiceException
import com.github.rain1208.sakenomi.domain.SettingKey
import com.github.rain1208.sakenomi.repository.GuildSettingsRepository
import java.time.LocalTime
import java.time.format.DateTimeFormatter
import java.time.format.DateTimeParseException
import java.time.temporal.ChronoUnit

/** `9:30` / `09:30` / `09:30:00` を受け付ける */
private val REMINDER_TIME_INPUT: DateTimeFormatter = DateTimeFormatter.ofPattern("H:mm[:ss]")

class SettingsService(
    private val settingsRepository: GuildSettingsRepository,
) {

    fun get(guildId: Long): GuildSettings = settingsRepository.find(guildId)

    fun set(guildId: Long, key: SettingKey, value: Long) {
        settingsRepository.set(guildId, key, value)
    }

    /**
     * リマインド送信時刻(JST)を設定する。Discord(`9:30` 等)と Web(`<input type="time">` の `09:30`)の
     * 両方の入力を受け付けるため、解釈はここに集約する
     */
    fun setReminderTime(guildId: Long, raw: String): LocalTime {
        val time = try {
            LocalTime.parse(raw.trim(), REMINDER_TIME_INPUT)
        } catch (e: DateTimeParseException) {
            throw ServiceException("リマインド時刻は `HH:mm` 形式(例: 12:00)で指定してください", e)
        }.truncatedTo(ChronoUnit.MINUTES)
        settingsRepository.setReminderTime(guildId, time)
        return time
    }

    /** 初期設定完了チェック。未完了ならユーザー向けエラー */
    fun requireComplete(guildId: Long): GuildSettings {
        val settings = get(guildId)
        if (!settings.isComplete) {
            val missing = missingKeys(settings).joinToString(", ") { "`${it.key}`" }
            throw ServiceException("初期設定が未完了です。`/settings set` で以下を設定してください: $missing")
        }
        return settings
    }

    private fun missingKeys(settings: GuildSettings): List<SettingKey> = buildList {
        if (settings.eventCategoryId == null) add(SettingKey.EVENT_CATEGORY)
        if (settings.archiveCategoryId == null) add(SettingKey.ARCHIVE_CATEGORY)
        if (settings.adminRoleId == null) add(SettingKey.ADMIN_ROLE)
        if (settings.logChannelId == null) add(SettingKey.LOG_CHANNEL)
        if (settings.recruitChannelId == null) add(SettingKey.RECRUIT_CHANNEL)
    }
}
