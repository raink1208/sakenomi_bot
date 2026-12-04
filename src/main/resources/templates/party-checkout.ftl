<#assign nav = "events">
<#include "_header.ftl">
<section class="check-in checkout">
  <a class="back-link" href="/g/${guildId?c}/events/${event.id?c}#party-${party.id?c}">
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 6l-6 6 6 6"/></svg>
    第${event.number}回 ${event.name} に戻る
  </a>
  <div class="page-head">
    <div>
      <h1>会計モード(受領登録)</h1>
      <p class="page-sub">第${event.number}回 ${event.name} · ${event.dateLabel!"開催日未定"}</p>
    </div>
    <#assign mode = "checkout">
    <#include "_reception-mode-switch.ftl">
  </div>

  <nav class="pill-tabs" aria-label="お店">
    <#list parties as p>
      <a class="pill-tab" href="/g/${guildId?c}/parties/${p.id?c}/checkout"<#if p.id == party.id> aria-current="page"</#if>>${p.orderNo}軒目 ${p.shopName}</a>
    </#list>
  </nav>

  <#if saved>
    <p class="success check-in-saved">受領金額を保存しました。</p>
  </#if>

  <#if people?size == 0>
    <p class="empty">参加者がいません。</p>
  <#else>
    <#assign hasTotal = party.totalAmount?? && party.totalAmount gt 0>
    <form method="post" action="/g/${guildId?c}/parties/${party.id?c}/checkout" id="checkout-form"<#if hasTotal> data-total="${party.totalAmount?c}"</#if>>
      <div class="check-in-panel">
        <div class="check-in-tally">
          <div>
            <div class="check-in-tally-label">受領合計</div>
            <div class="check-in-tally-main"><span data-tally="received">${party.receivedTotalText}</span><small> / <#if party.totalAmount??>${party.totalAmountText}<#else>会計金額 未確定</#if></small></div>
          </div>
          <div class="check-in-breakdown">
            <span><i class="check-in-dot present"></i>受領済 <b data-tally="paid">${paidCount}</b>人</span>
            <span><i class="check-in-dot"></i>未受領 <b data-tally="unpaid">${people?size - paidCount}</b>人</span>
            <span class="checkout-diff" id="checkout-diff" hidden></span>
          </div>
        </div>
        <div class="check-in-meter" aria-hidden="true"><span id="checkout-meter-bar"></span></div>
        <#if hasTotal>
          <p class="checkout-split-hint">割り勘の目安: 会計 ${party.totalAmountText} ÷ 欠席を除く <span data-tally="headcount"></span>人 = <b data-tally="split"></b>(100円単位で切り上げ)</p>
        <#else>
          <p class="checkout-split-hint">会計金額が未登録のため割り勘の目安は出せません。イベント詳細の「お店情報を編集」で登録できます。</p>
        </#if>

        <div class="check-in-tools">
          <label class="check-in-search" for="checkout-search">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
            <input type="search" id="checkout-search" placeholder="名前で絞り込み" autocomplete="off" aria-label="名前で絞り込み">
          </label>
          <div class="check-in-chips" role="group" aria-label="表示の絞り込み">
            <button type="button" class="check-in-chip" data-filter="all" aria-pressed="true">すべて ${people?size}</button>
            <button type="button" class="check-in-chip" data-filter="unpaid" aria-pressed="false">未受領 <span data-tally="unpaid">${people?size - paidCount}</span></button>
            <button type="button" class="check-in-chip" data-filter="paid" aria-pressed="false">受領済 <span data-tally="paid">${paidCount}</span></button>
          </div>
        </div>
      </div>

      <p class="check-in-list-note">画面下の「登録する金額」を決めてから名前をタップすると、その金額で受領済になります。同じ金額の人をもう一度タップすると未受領に戻ります。金額が違う人は、金額を変えてからタップしてください。受領済にした人は出席扱いになります。最後に「保存」を押してください。</p>

      <div class="check-in-grid">
        <#list people as p>
          <div class="checkout-tile" data-name="${p.name}" data-absent="${p.isAbsent?c}" data-saved="<#if p.amount??>${p.amount?c}</#if>">
            <input type="hidden" name="before_${p.id?c}" value="<#if p.amount??>${p.amount?c}</#if>">
            <input type="hidden" name="amount_${p.id?c}" value="<#if p.amount??>${p.amount?c}</#if>" data-amount>
            <button type="button" class="checkout-tile-main" aria-pressed="${(p.amount??)?c}" data-toggle>
              <span class="checkout-tile-top">
                <span class="check-in-name">${p.name}</span>
                <#if p.isOrganizer><span class="check-in-tag organizer">幹事</span></#if>
                <#if p.isGuest><span class="check-in-tag">ゲスト</span></#if>
                <#if p.isAbsent><span class="check-in-tag" data-tag="absent">欠席</span></#if>
              </span>
              <span class="checkout-tile-amount" data-amount-label><#if p.amount??>${p.amount?string("#,##0")}円<#else>未受領</#if></span>
            </button>
          </div>
        </#list>
        <p class="empty check-in-no-hit" id="checkout-no-hit" hidden>該当する参加者はいません。</p>
      </div>

      <div class="check-in-bar checkout-bar">
        <#-- 名前をタップしたときに登録する金額。長いリストをスクロールしても変えられるよう画面下に固定する -->
        <div class="check-in-bar-inner checkout-amount-row">
          <label class="checkout-amount-label" for="checkout-amount">登録する金額</label>
          <label class="amount-field checkout-amount-field">
            <span class="amount-unit">¥</span>
            <input type="number" id="checkout-amount" min="0" step="100" inputmode="numeric" placeholder="金額を入力" autocomplete="off" value="<#if defaultAmount??>${defaultAmount?c}</#if>">
          </label>
          <button type="button" class="checkout-step" data-step="-500" aria-label="500円減らす">−500</button>
          <button type="button" class="checkout-step" data-step="500" aria-label="500円増やす">+500</button>
          <div class="checkout-presets" role="group" aria-label="金額の候補">
            <#if hasTotal>
              <button type="button" class="checkout-preset" data-preset="split" aria-pressed="false">割り勘 <span data-tally="split"></span></button>
            </#if>
            <#-- 入力済みの金額のうち多いものを候補として出す(幹事だけ多め、など) -->
            <#list 1..3 as i>
              <button type="button" class="checkout-preset" data-preset="used" aria-pressed="false" hidden></button>
            </#list>
          </div>
        </div>
        <div class="check-in-bar-inner">
          <span class="check-in-save-state" id="checkout-save-state" role="status">変更はありません</span>
          <div class="spacer"></div>
          <button type="button" class="button secondary" id="checkout-bulk">
            <span class="checkout-bulk-long">未受領 <span data-tally="bulk"></span>人を <span data-tally="amount"></span>で受領済にする</span>
            <span class="checkout-bulk-short">未受領 <span data-tally="bulk"></span>人に一括入力</span>
          </button>
          <button type="submit" class="button">保存</button>
        </div>
      </div>
    </form>

    <script>
      (function () {
        var form = document.getElementById("checkout-form");
        var tiles = Array.prototype.slice.call(form.querySelectorAll(".checkout-tile"));
        var total = form.dataset.total ? Number(form.dataset.total) : 0;
        var amountInput = document.getElementById("checkout-amount");
        var search = document.getElementById("checkout-search");
        var usedPresets = Array.prototype.slice.call(form.querySelectorAll('[data-preset="used"]'));
        var stateEl = document.getElementById("checkout-save-state");
        var filter = "all";
        var notice = "";

        // ひらがな・カタカナ、全角・半角、大文字・小文字、空白の違いを無視して検索する
        function normalize(text) {
          return text.normalize("NFKC").toLowerCase().replace(/\s/g, "")
            .replace(/[ァ-ヶ]/g, function (c) { return String.fromCharCode(c.charCodeAt(0) - 0x60); });
        }
        function yen(n) { return n.toLocaleString("ja-JP") + "円"; }
        function toAmount(text) { var n = Math.floor(Number(text)); return n > 0 ? n : 0; }
        function amountOf(tile) { return toAmount(tile.querySelector("[data-amount]").value); }
        function setAmount(tile, n) { tile.querySelector("[data-amount]").value = n > 0 ? String(n) : ""; }
        function current() { return toAmount(amountInput.value); }
        function setCurrent(n) { amountInput.value = n > 0 ? String(n) : ""; notice = ""; update(); }
        function isAbsent(tile) { return tile.dataset.absent === "true"; }
        // サーバー側の初期値と同じく、欠席以外(受領済の人は欠席でも含める)の人数で割り 100円単位で切り上げる
        function headcount() { return tiles.filter(function (t) { return !isAbsent(t) || amountOf(t) > 0; }).length; }
        function split() { var h = headcount(); return total > 0 && h > 0 ? Math.ceil(total / h / 100) * 100 : 0; }
        function setTally(name, text) {
          document.querySelectorAll('[data-tally="' + name + '"]').forEach(function (el) { el.textContent = text; });
        }

        function update() {
          var amount = current();
          var splitAmount = split();
          var query = normalize(search.value);
          var received = 0, paid = 0, changed = 0, visible = 0, bulk = 0;
          var usage = {};
          tiles.forEach(function (tile) {
            var value = amountOf(tile);
            var isPaid = value > 0;
            var absent = isAbsent(tile);
            if (isPaid) {
              received += value;
              paid++;
              usage[value] = (usage[value] || 0) + 1;
            }
            if (!isPaid && !absent) bulk++;
            var isChanged = String(value || "") !== tile.dataset.saved;
            if (isChanged) changed++;
            tile.classList.toggle("is-paid", isPaid);
            tile.classList.toggle("is-absent", absent && !isPaid);
            tile.classList.toggle("is-changed", isChanged);
            tile.querySelector("[data-toggle]").setAttribute("aria-pressed", isPaid ? "true" : "false");
            tile.querySelector("[data-amount-label]").textContent = isPaid ? yen(value) : "未受領";
            var absentTag = tile.querySelector('[data-tag="absent"]');
            if (absentTag) absentTag.hidden = isPaid;
            var matches = (filter === "all" || (filter === "paid") === isPaid) &&
              (!query || normalize(tile.dataset.name).indexOf(query) !== -1);
            tile.hidden = !matches;
            if (matches) visible++;
          });

          setTally("received", yen(received));
          setTally("paid", paid);
          setTally("unpaid", tiles.length - paid);
          setTally("bulk", bulk);
          setTally("amount", amount > 0 ? yen(amount) : "-");
          setTally("headcount", headcount());
          setTally("split", splitAmount > 0 ? yen(splitAmount) : "-");

          // 金額の候補: 割り勘の目安と、入力済みの金額のうち人数が多い順に 3 つまで
          var splitPreset = form.querySelector('[data-preset="split"]');
          if (splitPreset) {
            splitPreset.dataset.value = splitAmount;
            splitPreset.setAttribute("aria-pressed", splitAmount > 0 && amount === splitAmount ? "true" : "false");
          }
          var used = Object.keys(usage).map(Number)
            .filter(function (v) { return v !== splitAmount; })
            .sort(function (a, b) { return usage[b] - usage[a] || b - a; })
            .slice(0, usedPresets.length);
          usedPresets.forEach(function (button, i) {
            var value = used[i];
            button.hidden = value === undefined;
            if (value === undefined) return;
            button.dataset.value = value;
            button.textContent = yen(value);
            button.setAttribute("aria-pressed", amount === value ? "true" : "false");
          });

          var diffEl = document.getElementById("checkout-diff");
          if (total > 0) {
            var diff = received - total;
            diffEl.hidden = false;
            diffEl.textContent = diff < 0 ? "不足 " + yen(-diff) : diff > 0 ? "超過 " + yen(diff) : "差額なし";
            diffEl.className = "checkout-diff " + (diff < 0 ? "short" : diff > 0 ? "over" : "even");
          }
          // 会計金額があれば受領額の割合、なければ受領済の人数の割合を表示する
          var ratio = total > 0 ? received / total : paid / tiles.length;
          document.getElementById("checkout-meter-bar").style.width = Math.min(100, ratio * 100) + "%";
          document.getElementById("checkout-no-hit").hidden = visible > 0;
          document.getElementById("checkout-bulk").disabled = bulk === 0 || amount === 0;
          amountInput.closest(".checkout-amount-field").classList.toggle("is-empty", amount === 0);

          if (notice) {
            stateEl.textContent = notice;
          } else {
            stateEl.textContent = changed > 0 ? "未保存の変更 " + changed + "件" : "変更はありません";
          }
          stateEl.classList.toggle("dirty", changed > 0 || !!notice);
          form.dataset.dirty = changed > 0 ? "1" : "0";
        }

        form.addEventListener("click", function (e) {
          var toggle = e.target.closest("[data-toggle]");
          if (toggle) {
            var tile = toggle.closest(".checkout-tile");
            var amount = current();
            var value = amountOf(tile);
            notice = "";
            if (value > 0 && (amount === 0 || value === amount)) {
              // 登録する金額と同じ人(金額が未入力なら受領済の人)をタップしたら未受領に戻す
              setAmount(tile, 0);
            } else if (amount > 0) {
              setAmount(tile, amount);
            } else {
              notice = "先に「登録する金額」を入力してください";
              amountInput.focus();
            }
            update();
            return;
          }
          var step = e.target.closest("[data-step]");
          if (step) {
            setCurrent(Math.max(0, current() + Number(step.dataset.step)));
            return;
          }
          var preset = e.target.closest("[data-preset]");
          if (preset) setCurrent(toAmount(preset.dataset.value));
        });

        // 金額や検索語の入力中に Enter を押してもフォームを送信しない(保存は「保存」ボタンだけ)
        [amountInput, search].forEach(function (input) {
          input.addEventListener("keydown", function (e) {
            if (e.key === "Enter") {
              e.preventDefault();
              input.blur();
            }
          });
        });
        amountInput.addEventListener("input", function () { notice = ""; update(); });
        search.addEventListener("input", update);
        form.querySelectorAll(".check-in-chip").forEach(function (chip) {
          chip.addEventListener("click", function () {
            filter = chip.dataset.filter;
            form.querySelectorAll(".check-in-chip").forEach(function (c) { c.setAttribute("aria-pressed", c === chip ? "true" : "false"); });
            update();
          });
        });
        document.getElementById("checkout-bulk").addEventListener("click", function () {
          var amount = current();
          tiles.forEach(function (tile) {
            if (amountOf(tile) === 0 && !isAbsent(tile)) setAmount(tile, amount);
          });
          update();
        });
        form.addEventListener("submit", function () { form.dataset.dirty = "0"; });

        // 未保存の変更があるままページを離れようとしたら確認する(受付モードと同じ仕組み)。
        // hx-boost のリンク遷移は beforeunload が発火しないため、リンクのクリックをキャプチャして止める
        function guardLeave(e) {
          if (form.dataset.dirty !== "1" || !e.target.closest("a[href]")) return;
          if (!confirm("保存していない変更があります。破棄して移動しますか?")) {
            e.preventDefault();
            e.stopPropagation();
          }
        }
        document.querySelector(".topbar").addEventListener("click", guardLeave, true);
        document.querySelector("main").addEventListener("click", guardLeave, true);
        window.onbeforeunload = function (e) {
          var f = document.getElementById("checkout-form");
          if (f && f.dataset.dirty === "1") {
            e.preventDefault();
            e.returnValue = "";
          }
        };

        update();
      })();
    </script>
  </#if>
</section>
<#include "_footer.ftl">
