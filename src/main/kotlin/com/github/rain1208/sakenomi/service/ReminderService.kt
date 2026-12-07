package com.github.rain1208.sakenomi.service

import com.github.rain1208.sakenomi.discord.DiscordGateway
import com.github.rain1208.sakenomi.domain.Event
import com.github.rain1208.sakenomi.repository.EventRepository
import com.github.rain1208.sakenomi.repository.PartyRepository
import com.github.rain1208.sakenomi.util.AppTime
import com.github.rain1208.sakenomi.util.EventEmbeds
import net.dv8tion.jda.api.Permission
import net.dv8tion.jda.api.entities.Guild
import net.dv8tion.jda.api.entities.channel.concrete.TextChannel
import net.dv8tion.jda.api.exceptions.ErrorResponseException
import net.dv8tion.jda.api.exceptions.InsufficientPermissionException
import org.slf4j.LoggerFactory
import java.time.LocalDate
import java.time.ZonedDateTime

/**
 * 開催日前日のリマインド(仕様書 §10.11)。
 * 定期的に [runOnce] が呼ばれ、「開催日が明日」かつ「ギルドの送信時刻を過ぎた」未リマインドのイベントへ通知する。
 * 送信済みかどうかは events.reminded_for_date(どの開催日に対して送ったか)で管理するため、
 * 開催日が変更されると新しい開催日の前日に改めて通知される
 */
class ReminderService(
    private val eventRepository: EventRepository,
    private val partyRepository: PartyRepository,
    private val rosterService: RosterService,
    private val settingsService: SettingsService,
    private val gateway: DiscordGateway,
    private val auditLogger: AuditLogger,
) {
    private val logger = LoggerFactory.getLogger(javaClass)

    fun runOnce(now: ZonedDateTime = ZonedDateTime.now(AppTime.ZONE)) {
        val tomorrow = now.toLocalDate().plusDays(1)
        val currentTime = now.toLocalTime()
        eventRepository.listReminderCandidates(tomorrow)
            .groupBy { it.guildId }
            .forEach { (guildId, events) ->
                if (currentTime < settingsService.get(guildId).effectiveReminderTime) return@forEach
                events.forEach { event ->
                    // 1 件の失敗で同じ回の他イベントへの送信を止めない
                    runCatching { remind(event, tomorrow) }
                        .onFailure { logger.error("リマインド処理で予期しないエラーが発生しました (event={})", event.id, it) }
                }
            }
    }

    private fun remind(event: Event, eventDate: LocalDate) {
        if (!eventRepository.claimReminder(event.id, eventDate)) return

        // Bot がギルドから外された場合は送り先が無いため、再送もしない
        val guild = gateway.findGuild(event.guildId) ?: run {
            logger.warn("リマインド対象のギルドが見つかりません (guild={}, event={})", event.guildId, event.id)
            return
        }
        val channel = guild.getTextChannelById(event.channelId) ?: run {
            giveUp(guild, event, "イベントチャンネルが見つかりません(削除された可能性があります)")
            return
        }
        warnIfRoleNotMentionable(guild, event, channel)

        val content = "<@&${event.roleId}> 明日は「第${event.number}回 ${event.name}」の開催日です!"
        val embed = EventEmbeds.reminder(
            event = event,
            firstParty = partyRepository.findByOrder(event.id, 1),
            roster = rosterService.count(event.id).text,
        )
        try {
            gateway.sendReminder(channel, event.roleId, content, embed)
            logger.info("リマインドを送信しました (guild={}, event={}, eventDate={})", guild.idLong, event.id, eventDate)
        } catch (e: InsufficientPermissionException) {
            giveUp(guild, event, "Bot にイベントチャンネルへの送信権限がありません(${e.permission.getName()})")
        } catch (e: ErrorResponseException) {
            if (e.isServerError) {
                // Discord 側の一時的な障害は確保を取り消し、次回のチェックで再送する
                eventRepository.releaseReminder(event.id, eventDate)
                logger.warn("Discord の一時的なエラーでリマインドを送れませんでした。次回再送します (event={})", event.id, e)
            } else {
                giveUp(guild, event, "Discord がメッセージ送信を拒否しました(${e.errorResponse.meaning})")
            }
        } catch (e: Exception) {
            // 通信エラー等。一時的とみなして再送する
            eventRepository.releaseReminder(event.id, eventDate)
            logger.warn("リマインドの送信に失敗しました。次回再送します (event={})", event.id, e)
        }
    }

    /** 再送しても成功しない失敗。毎分エラーを繰り返さないよう送信済み扱いのまま運営に知らせる */
    private fun giveUp(guild: Guild, event: Event, reason: String) {
        logger.error("リマインドを送信できませんでした (guild={}, event={}): {}", guild.idLong, event.id, reason)
        auditLogger.reminderFailed(guild, event, reason)
    }

    /**
     * イベントロールは作成時にメンション可能にしているが、Discord 上で後から変更されると
     * Bot に「全てのロールにメンション」権限が無い限り通知が飛ばない(送信自体は成功する)
     */
    private fun warnIfRoleNotMentionable(guild: Guild, event: Event, channel: TextChannel) {
        val role = guild.getRoleById(event.roleId) ?: return
        if (!role.isMentionable && !guild.selfMember.hasPermission(channel, Permission.MESSAGE_MENTION_EVERYONE)) {
            logger.warn(
                "イベントロールがメンション不可のため、リマインドの通知が届きません (guild={}, event={}, role={})",
                guild.idLong,
                event.id,
                role.idLong,
            )
        }
    }
}
