package com.github.rain1208.sakenomi.util

import java.time.LocalTime
import java.time.ZoneId
import java.time.format.DateTimeFormatter

/**
 * アプリ全体で扱う日時の基準。コンテナは UTC で動作するため、
 * 「今日」「現在時刻」はタイムゾーンを省略せず必ず [ZONE] で求める
 */
object AppTime {
    val ZONE: ZoneId = ZoneId.of("Asia/Tokyo")

    private val TIME_FORMAT: DateTimeFormatter = DateTimeFormatter.ofPattern("HH:mm")

    fun formatTime(time: LocalTime): String = time.format(TIME_FORMAT)
}
