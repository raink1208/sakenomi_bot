package com.github.rain1208.sakenomi.util

import com.github.rain1208.sakenomi.domain.Event
import com.github.rain1208.sakenomi.domain.Party
import net.dv8tion.jda.api.EmbedBuilder
import net.dv8tion.jda.api.entities.MessageEmbed
import java.time.format.DateTimeFormatter
import java.time.format.TextStyle
import java.util.Locale

object EventEmbeds {

    private val DATE_FORMAT: DateTimeFormatter = DateTimeFormatter.ofPattern("yyyy/MM/dd")

    private const val COLOR_RECRUIT = 0xF1C40F
    private const val COLOR_CHANNEL = 0x3498DB
    private const val COLOR_REMINDER = 0xE67E22

    fun formatDate(event: Event): String = event.eventDate?.format(DATE_FORMAT) ?: "未定"

    fun formatYen(amount: Long): String = "%,d円".format(amount)

    /** 募集チャンネルに投稿する募集メッセージ */
    fun recruit(event: Event): MessageEmbed = EmbedBuilder()
        .setTitle("🍻 第${event.number}回 ${event.name}")
        .setDescription("下の「参加する」ボタンを押すと参加登録され、専用チャンネルが見えるようになります。")
        .addField("開催エリア", event.area, true)
        .addField("開催日", formatDate(event), true)
        .addField("幹事", "<@${event.organizerUserId}>", true)
        .setColor(COLOR_RECRUIT)
        .build()

    /** イベントチャンネルの案内メッセージ */
    fun welcome(event: Event): MessageEmbed = EmbedBuilder()
        .setTitle("🍻 第${event.number}回 ${event.name}")
        .setDescription("このチャンネルはイベント参加者専用です。\n参加をキャンセルする場合は下のボタンを押してください。")
        .addField("開催エリア", event.area, true)
        .addField("開催日", formatDate(event), true)
        .addField("幹事", "<@${event.organizerUserId}>", true)
        .setColor(COLOR_CHANNEL)
        .build()

    /**
     * 開催日前日のリマインド。イベントロールへのメンションは本文側で行う(Embed 内のメンションは通知されない)
     * @param roster 参加人数の表示(「7人(うちゲスト2人)」)
     */
    fun reminder(event: Event, firstParty: Party?, roster: String): MessageEmbed {
        val date = event.eventDate
        val dateLabel = date
            ?.let { "${it.format(DATE_FORMAT)}(${it.dayOfWeek.getDisplayName(TextStyle.SHORT, Locale.JAPANESE)})" }
            ?: "未定"
        val shopLabel = firstParty
            ?.let { party -> listOfNotNull(party.shopName, party.note?.takeIf { it.isNotBlank() }).joinToString("\n") }
            ?: "未定"
        return EmbedBuilder()
            .setTitle("🔔 明日開催:第${event.number}回 ${event.name}")
            .setDescription("明日はいよいよ開催日です。参加予定の方は予定の確認をお願いします!")
            .addField("開催日", dateLabel, true)
            .addField("開催エリア", event.area, true)
            .addField("幹事", "<@${event.organizerUserId}>", true)
            .addField("1軒目", shopLabel, false)
            .addField("参加者", roster, true)
            .setColor(COLOR_REMINDER)
            .build()
    }
}
