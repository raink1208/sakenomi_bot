<#-- 受付モード / 会計モードの切り替え。include 前に mode = "check-in" | "checkout" を assign する -->
<nav class="mode-switch" aria-label="モード">
  <a href="/g/${guildId?c}/parties/${party.id?c}/check-in"<#if mode == "check-in"> aria-current="page"</#if>>
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="3"/><path d="M8 12l3 3 5-6"/></svg>
    受付(出席)
  </a>
  <a href="/g/${guildId?c}/parties/${party.id?c}/checkout"<#if mode == "checkout"> aria-current="page"</#if>>
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/><path d="M6 12h.01M18 12h.01"/></svg>
    会計(受領)
  </a>
</nav>
