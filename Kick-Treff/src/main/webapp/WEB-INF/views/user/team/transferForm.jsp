<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  LDR-TEAM-04.01  팀장 권한 양도 폼
  URL  : /user/team/transferForm.do?club_num=...
  POST : /user/team/transfer.do
--%>
<c:set var="pageTitle" value="팀장 권한 양도" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="club-transfer" />
<c:set var="pageCss"    value="club-disband.css" /><%-- amber 오버라이드 인라인 처리 --%>
<c:set var="ctx"        value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp"%>

<div class="pg-header">
    <div class="pg-eyebrow">LDR · TEAM · TRANSFER</div>
    <h1 class="pg-title">TRANSFER <span class="invert-amber">LEADER</span></h1>
    <p class="pg-desc">권한 양도 후에는 일반 팀원으로 전환되며, 되돌릴 수 없습니다.</p>
</div>

<%-- 오류 메시지 --%>
<c:if test="${not empty errorMsg}">
    <div class="kt-alert kt-alert-danger" style="max-width:760px;margin:0 auto 20px;">
        <span class="kt-alert-icon">✕</span>
        <div class="kt-alert-content">
            <div class="kt-alert-title">오류</div>
            <c:out value="${errorMsg}" />
        </div>
    </div>
</c:if>

<div class="tf-wrap">

    <%-- ── 팀원이 없을 때 ── --%>
    <c:if test="${empty memberList}">
        <div class="tf-empty-state">
            <div class="tf-empty-icon">👥</div>
            <div class="tf-empty-title">양도할 팀원이 없습니다</div>
            <p class="tf-empty-desc">
                팀장 권한을 양도하려면 소속 팀원이 1명 이상 있어야 합니다.<br>
                팀원을 추가한 후 다시 시도하거나, 팀을 해체해 주세요.
            </p>
            <div class="tf-empty-actions">
                <a href="${ctx}/user/team/detail.do?club_num=${club.club_num}"
                   class="db-btn db-btn-cancel">돌아가기</a>
                <a href="${ctx}/user/team/disbandForm.do?club_num=${club.club_num}"
                   class="db-btn db-btn-danger">클럽 해체</a>
            </div>
        </div>
    </c:if>

    <%-- ── 팀원 있을 때 ── --%>
    <c:if test="${not empty memberList}">

        <%-- 경고 안내 --%>
        <div class="tf-warning-box">
            <div class="db-warning-head">
                <span class="db-warning-icon" style="color:var(--bs-amber)">⚠</span>
                <span class="db-warning-title">양도 전 확인하세요</span>
            </div>
            <ul class="db-warning-list">
                <li>권한 양도 즉시 귀하는 <strong>일반 팀원</strong>으로 전환됩니다.</li>
                <li>새 팀장은 팀 정보 수정·팀원 관리·매치 개설 등 모든 팀장 권한을 갖습니다.</li>
                <li>양도를 취소하거나 되돌리려면 <strong>새 팀장이 다시 양도</strong>해야 합니다.</li>
                <li><strong>이 작업은 즉시 처리되며 취소할 수 없습니다.</strong></li>
            </ul>
        </div>

        <%-- 폼 시작 --%>
        <form id="transferForm" method="post" action="${ctx}/user/team/transfer.do">
            <input type="hidden" name="club_num"      value="${club.club_num}">
            <input type="hidden" name="targetUserNum" id="targetUserNum" value="">

            <%-- ── Step 1. 팀원 선택 ── --%>
            <div class="tf-panel">
                <div class="tf-panel-head">
                    <div class="tf-panel-title">
                        <span class="tf-step-num">1</span>
                        새 팀장 선택
                    </div>
                    <span class="tf-panel-sub">${memberCount}명 중 선택</span>
                </div>
                <div class="tf-panel-body">

                    <%-- 선택된 팀원 표시 배너 (초기 숨김) --%>
                    <div class="tf-selected-banner" id="selectedBanner" style="display:none;">
                        <span class="tf-selected-label">선택된 팀장</span>
                        <span class="tf-selected-name" id="selectedName"></span>
                        <span class="tf-selected-arrow">→</span>
                        <span class="tf-selected-badge">NEW LEADER</span>
                    </div>

                    <%-- 팀원 카드 그리드 --%>
                    <div class="tf-member-grid">
                        <c:forEach var="m" items="${memberList}">
                            <div class="tf-member-card" id="card-${m.userNum}"
                                 onclick="selectMember(${m.userNum}, '${m.nickname}')">
                                <div class="tf-member-check" id="check-${m.userNum}">✓</div>

                                <%-- 프로필 이미지 --%>
                                <div class="tf-member-avatar">
								    <c:choose>
								        <c:when test="${not empty m.profileImage}">
								
								            <c:choose>
								                <%-- 외부 URL --%>
								                <c:when test="${fn:startsWith(m.profileImage, 'http://') or fn:startsWith(m.profileImage, 'https://')}">
								                    <c:set var="transferProfileSrc" value="${m.profileImage}" />
								                </c:when>
								
								                <%-- /upload/a.png, /uploads/profile/a.png --%>
								                <c:when test="${fn:startsWith(m.profileImage, '/')}">
								                    <c:set var="transferProfileSrc" value="${ctx}${m.profileImage}" />
								                </c:when>
								
								                <%-- upload/a.png, uploads/profile/a.png --%>
								                <c:when test="${fn:startsWith(m.profileImage, 'upload/') or fn:startsWith(m.profileImage, 'uploads/')}">
								                    <c:set var="transferProfileSrc" value="${ctx}/${m.profileImage}" />
								                </c:when>
								
								                <%-- 파일명만 있는 경우 --%>
								                <c:otherwise>
								                    <c:set var="transferProfileSrc" value="${ctx}/upload/${m.profileImage}" />
								                </c:otherwise>
								            </c:choose>
								
								            <img src="${transferProfileSrc}"
								                 alt="${m.nickname}"
								                 class="tf-avatar-img"
								                 onerror="this.style.display='none';">
								
								        </c:when>
								        <c:otherwise>
								            <span class="tf-avatar-initial">
								                ${m.nickname.charAt(0)}
								            </span>
								        </c:otherwise>
								    </c:choose>
								</div>

                                <%-- 닉네임 --%>
                                <div class="tf-member-name">${m.nickname}</div>

                                <%-- 티어 배지 --%>
                                <div class="tf-member-tier">
                                    <c:choose>
                                        <c:when test="${m.tierScore >= 2000}">
                                            <span class="tf-tier tf-tier-diamond">DIAMOND</span>
                                        </c:when>
                                        <c:when test="${m.tierScore >= 1500}">
                                            <span class="tf-tier tf-tier-platinum">PLATINUM</span>
                                        </c:when>
                                        <c:when test="${m.tierScore >= 1000}">
                                            <span class="tf-tier tf-tier-gold">GOLD</span>
                                        </c:when>
                                        <c:when test="${m.tierScore >= 500}">
                                            <span class="tf-tier tf-tier-silver">SILVER</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="tf-tier tf-tier-bronze">BRONZE</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                            </div>
                        </c:forEach>
                    </div>

                    <div class="db-msg db-msg--err" id="memberMsg"></div>
                </div>
            </div>

            <%-- ── Step 2. 비밀번호 확인 ── --%>
            <div class="tf-panel tf-panel--locked" id="step2Panel">
                <div class="tf-panel-head">
                    <div class="tf-panel-title">
                        <span class="tf-step-num">2</span>
                        비밀번호 확인
                    </div>
                </div>
                <div class="tf-panel-body">
                    <label class="db-label" for="passwd">
                        권한 양도를 위해 본인 비밀번호를 입력하세요
                    </label>
                    <input class="db-input" type="password" id="passwd"
                           name="passwd" autocomplete="current-password"
                           placeholder="현재 비밀번호">
                    <div class="db-msg" id="passwdMsg"></div>
                </div>
            </div>

            <%-- ── 버튼 ── --%>
            <div class="db-actions" style="margin-top:24px;">
                <a href="${ctx}/user/team/detail.do?club_num=${club.club_num}"
                   class="db-btn db-btn-cancel">취소</a>
                <button type="submit" class="db-btn tf-btn-transfer" id="submitBtn" disabled>
                    권한 양도
                </button>
            </div>

            <p class="db-final-warn">
                위 내용을 확인했으며, 팀장 권한 양도가 <strong>즉시 처리되고 되돌릴 수 없음</strong>을 이해합니다.
            </p>

        </form>

    </c:if>

</div><%-- /tf-wrap --%>

<%-- ── CSS ── --%>
<style>
.pg-title .invert-amber {
    background: var(--bs-amber);
    color: var(--bs-black);
    padding: 0 6px;
}

.tf-wrap { max-width: 760px; margin: 0 auto; }

/* 경고 박스 (amber) */
.tf-warning-box {
    background: rgba(255,184,0,.06);
    border: 1px solid rgba(255,184,0,.3);
    border-left: 4px solid var(--bs-amber);
    padding: 18px 20px;
    margin-bottom: 20px;
}

/* 빈 상태 */
.tf-empty-state {
    text-align: center;
    padding: 56px 24px;
    background: var(--bs-black-90);
    border: 1px solid var(--bs-border);
}
.tf-empty-icon  { font-size: 40px; margin-bottom: 14px; }
.tf-empty-title {
    font-family: var(--bs-font-heading);
    font-weight: 700;
    font-size: 18px;
    color: var(--bs-white);
    margin-bottom: 10px;
}
.tf-empty-desc {
    font-size: 13px;
    color: var(--bs-gray-80);
    line-height: 1.7;
    margin-bottom: 24px;
}
.tf-empty-actions { display: flex; gap: 10px; justify-content: center; }

/* 패널 */
.tf-panel {
    background: var(--bs-black-90);
    border: 1px solid var(--bs-border);
    margin-bottom: 12px;
    transition: opacity .2s;
}

.tf-panel--locked {
    opacity: .35;
    pointer-events: none;
}

.tf-panel--locked.active {
    opacity: 1;
    pointer-events: auto;
}

.tf-panel-head {
    background: var(--bs-black);
    padding: 14px 20px;
    border-bottom: 1px solid var(--bs-border);
    display: flex;
    align-items: center;
    justify-content: space-between;
}

.tf-panel-title {
    display: flex;
    align-items: center;
    gap: 10px;
    font-family: var(--bs-font-display);
    font-size: 14px;
    letter-spacing: 2px;
    text-transform: uppercase;
    color: var(--bs-white);
}

.tf-step-num {
    width: 24px;
    height: 24px;
    border-radius: 50%;
    background: var(--bs-black-60);
    border: 1px solid var(--bs-border-hi);
    color: var(--bs-gray-80);
    font-family: var(--bs-font-mono);
    font-size: 11px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}

.tf-panel--locked .tf-step-num { background: var(--bs-border); }

.tf-panel-sub {
    font-family: var(--bs-font-mono);
    font-size: 11px;
    color: var(--bs-gray-80);
}

.tf-panel-body { padding: 20px; }

/* 선택된 팀원 배너 */
.tf-selected-banner {
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 10px 14px;
    background: rgba(255,184,0,.08);
    border: 1px solid rgba(255,184,0,.3);
    margin-bottom: 16px;
}

.tf-selected-label {
    font-family: var(--bs-font-mono);
    font-size: 10px;
    letter-spacing: 1px;
    color: var(--bs-gray-80);
}

.tf-selected-name {
    font-family: var(--bs-font-heading);
    font-weight: 700;
    font-size: 14px;
    color: var(--bs-white);
}

.tf-selected-arrow { color: var(--bs-gray-80); font-size: 14px; }

.tf-selected-badge {
    font-family: var(--bs-font-mono);
    font-size: 10px;
    letter-spacing: 1px;
    padding: 3px 8px;
    border: 1px solid var(--bs-amber);
    color: var(--bs-amber);
}

/* 팀원 카드 그리드 */
.tf-member-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(140px, 1fr));
    gap: 10px;
}

/* 팀원 카드 */
.tf-member-card {
    position: relative;
    background: var(--bs-black-80);
    border: 1.5px solid var(--bs-border);
    padding: 18px 12px 14px;
    text-align: center;
    cursor: pointer;
    transition: border-color .15s, background .15s;
    user-select: none;
}

.tf-member-card:hover {
    border-color: var(--bs-border-hi);
    background: var(--bs-black-60);
}

.tf-member-card.selected {
    border-color: var(--bs-amber);
    background: rgba(255,184,0,.06);
}

/* 체크 인디케이터 */
.tf-member-check {
    position: absolute;
    top: 8px;
    right: 8px;
    width: 20px;
    height: 20px;
    border-radius: 50%;
    background: var(--bs-border);
    border: 1.5px solid var(--bs-border-hi);
    color: var(--bs-black);
    font-size: 11px;
    display: flex;
    align-items: center;
    justify-content: center;
    opacity: 0;
    transition: opacity .15s, background .15s;
}

.tf-member-card.selected .tf-member-check {
    opacity: 1;
    background: var(--bs-amber);
    border-color: var(--bs-amber);
}

/* 아바타 */
.tf-member-avatar {
    width: 56px;
    height: 56px;
    border-radius: 50%;
    background: var(--bs-black-60);
    border: 1px solid var(--bs-border-hi);
    margin: 0 auto 10px;
    display: flex;
    align-items: center;
    justify-content: center;
    overflow: hidden;
    transition: border-color .15s;
}

.tf-member-card.selected .tf-member-avatar {
    border-color: var(--bs-amber);
    box-shadow: 0 0 0 3px rgba(255,184,0,.15);
}

.tf-avatar-img {
    width: 100%;
    height: 100%;
    object-fit: cover;
}

.tf-avatar-initial {
    font-family: var(--bs-font-display);
    font-size: 20px;
    color: var(--bs-gray-80);
}

/* 닉네임 */
.tf-member-name {
    font-family: var(--bs-font-heading);
    font-weight: 700;
    font-size: 13px;
    color: var(--bs-white);
    margin-bottom: 6px;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

/* 티어 뱃지 */
.tf-member-tier { display: flex; justify-content: center; }

.tf-tier {
    font-family: var(--bs-font-mono);
    font-size: 9px;
    letter-spacing: 1px;
    padding: 2px 7px;
    border: 1px solid;
}

.tf-tier-diamond  { color: var(--tier-diamond);  border-color: var(--tier-diamond); }
.tf-tier-platinum { color: var(--tier-platinum); border-color: var(--tier-platinum); }
.tf-tier-gold     { color: var(--tier-gold);     border-color: var(--tier-gold); }
.tf-tier-silver   { color: var(--tier-silver);   border-color: var(--tier-silver); }
.tf-tier-bronze   { color: var(--tier-bronze);   border-color: var(--tier-bronze); }

/* 양도 버튼 (amber) */
.tf-btn-transfer {
    background: var(--bs-amber);
    border-color: var(--bs-amber);
    color: var(--bs-black);
}

.tf-btn-transfer:hover:not(:disabled) {
    background: #e6a600;
    border-color: #e6a600;
}

.tf-btn-transfer:disabled {
    opacity: .35;
    cursor: not-allowed;
}

.db-msg--err { color: var(--bs-red); font-family: var(--bs-font-mono); font-size: 11px; margin-top: 6px; }

@media (max-width: 540px) {
    .tf-member-grid { grid-template-columns: repeat(2, 1fr); }
}
</style>

<%-- ── JavaScript ── --%>
<script>
(function () {
    var selectedUserNum  = 0;
    var step2Panel  = document.getElementById('step2Panel');
    var submitBtn   = document.getElementById('submitBtn');
    var targetInput = document.getElementById('targetUserNum');
    var selectedBanner = document.getElementById('selectedBanner');
    var selectedNameEl = document.getElementById('selectedName');
    var passwdInput = document.getElementById('passwd');
    var memberMsg   = document.getElementById('memberMsg');

    /* ── 팀원 카드 선택 ─────────────────────────────────────── */
    window.selectMember = function (userNum, nickname) {

        // 이전 선택 해제
        if (selectedUserNum > 0) {
            var prevCard = document.getElementById('card-' + selectedUserNum);
            if (prevCard) prevCard.classList.remove('selected');
        }

        // 같은 카드 재클릭 → 선택 취소
        if (selectedUserNum === userNum) {
            selectedUserNum = 0;
            targetInput.value = '';
            selectedBanner.style.display = 'none';
            step2Panel.classList.remove('active');
            submitBtn.disabled = true;
            return;
        }

        // 신규 선택
        selectedUserNum   = userNum;
        targetInput.value = userNum;

        var card = document.getElementById('card-' + userNum);
        if (card) card.classList.add('selected');

        // 선택 배너 업데이트
        selectedNameEl.textContent = nickname;
        selectedBanner.style.display = 'flex';

        // Step 2 활성화
        step2Panel.classList.add('active');
        memberMsg.textContent = '';

        updateSubmitState();
    };

    /* ── 비밀번호 입력 시 버튼 상태 ────────────────────────── */
    if (passwdInput) {
        passwdInput.addEventListener('input', updateSubmitState);
    }

    function updateSubmitState() {
        var pwdOk = passwdInput && passwdInput.value.length >= 4;
        submitBtn.disabled = !(selectedUserNum > 0 && pwdOk);
    }

    /* ── 폼 제출 전 최종 검증 ───────────────────────────────── */
    var form = document.getElementById('transferForm');
    if (form) {
        form.addEventListener('submit', function (e) {
            if (selectedUserNum <= 0) {
                e.preventDefault();
                memberMsg.textContent = '새 팀장으로 지정할 팀원을 선택하세요.';
                memberMsg.className   = 'db-msg db-msg--err';
                return;
            }
            if (!passwdInput || passwdInput.value.trim().length === 0) {
                e.preventDefault();
                document.getElementById('passwdMsg').textContent = '비밀번호를 입력하세요.';
                document.getElementById('passwdMsg').className   = 'db-msg db-msg--err';
                passwdInput.focus();
            }
        });
    }
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp"%>
