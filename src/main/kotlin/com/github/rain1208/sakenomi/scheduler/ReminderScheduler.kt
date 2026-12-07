package com.github.rain1208.sakenomi.scheduler

import com.github.rain1208.sakenomi.service.ReminderService
import org.slf4j.LoggerFactory
import java.util.concurrent.Executors
import java.util.concurrent.ScheduledExecutorService
import java.util.concurrent.TimeUnit

/**
 * リマインドの定期チェック。時刻ちょうどに予約するのではなく 1 分おきに「送るべきイベント」を探す方式のため、
 * Bot 停止中に送信時刻を過ぎても、開催日前日のうちに起動すれば送信される
 */
class ReminderScheduler(
    private val reminderService: ReminderService,
) {
    private val logger = LoggerFactory.getLogger(javaClass)

    private val executor: ScheduledExecutorService = Executors.newSingleThreadScheduledExecutor { runnable ->
        Thread(runnable, "reminder-scheduler").apply { isDaemon = true }
    }

    /** JDA の ready 後(DiscordGateway に JDA を紐付けた後)に呼び出す */
    fun start() {
        executor.scheduleWithFixedDelay(::tick, INITIAL_DELAY_SECONDS, INTERVAL_SECONDS, TimeUnit.SECONDS)
        logger.info("リマインドの定期チェックを開始しました({}秒間隔)", INTERVAL_SECONDS)
    }

    private fun tick() {
        // 例外が外に漏れると以後の実行が黙って止まるため、ここで必ず捕捉する
        try {
            reminderService.runOnce()
        } catch (e: Throwable) {
            logger.error("リマインドの定期チェックに失敗しました", e)
        }
    }

    private companion object {
        const val INITIAL_DELAY_SECONDS = 10L
        const val INTERVAL_SECONDS = 60L
    }
}
