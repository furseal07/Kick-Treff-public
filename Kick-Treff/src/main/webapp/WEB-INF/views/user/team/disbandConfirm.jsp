<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<%--
  LDR-TEAM-03.01  클럽 해체 확인 폼
  URL  : /user/team/disbandForm.do?club_num=...  (GET)
  POST : /user/team/disband.do

  확인 절차 (2단계)
  1. 클럽명 재입력 → JS 실시간 검증
  2. 비밀번호 입력 → 서버 BCrypt 검증
--%>
<c:set var="pageTitle" value="클럽 해체" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="club-info" />
<c:set var="pageCss"    value="club-disband.css" />
<c:set var="ctx"        value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header.jsp"%>

<div class="pg-header db-page-header">
    <div class="pg-eyebrow">TEAM · DISBAND</div>
    <h1 class="pg-title">클럽 해체</h1>
    <p class="pg-desc">이 작업은 되돌릴 수 없습니다.</p>
</div>

<%-- ── 오류 메시지 ── --%>
<c:if test="${not empty errorMsg}">
    <div class="kt-alert kt-alert-danger" style="max-width:640px;margin:0 auto 20px;">
        <span class="kt-alert-icon">✕</span>
        <div class="kt-alert-content">
            <div class="kt-alert-title">오류</div>
            <c:out value="${errorMsg}" />
        </div>
    </div>
</c:if>

<div class="db-wrap">

    <%-- ── 해체 경고 안내 박스 ── --%>
    <div class="db-warning-box">
        <div class="db-warning-head">
            <span class="db-warning-icon">⚠</span>
            <span class="db-warning-title">해체 전 반드시 확인하세요</span>
        </div>
        <ul class="db-warning-list">
            <li>모든 팀원(<strong>${memberCount}명</strong>)이 즉시 <strong>무소속</strong> 상태가 됩니다.</li>
            <c:choose>
                <c:when test="${activeMatchCount > 0}">
                    <li class="danger">진행 중·예정된 매치 <strong>${activeMatchCount}건</strong>이 자동으로 <strong>취소</strong>되며 상대팀에 알림이 발송됩니다.</li>
                </c:when>
                <c:otherwise>
                    <li>진행 중인 매치가 없습니다.</li>
                </c:otherwise>
            </c:choose>
            <li>팀 로고 및 이미지 파일은 서버에서 삭제됩니다.</li>
            <li>팀명·전적·경기 기록은 <strong>보존</strong>됩니다.</li>
            <li><strong>해체된 팀은 복구할 수 없습니다.</strong></li>
        </ul>
    </div>

    <%-- ── 해체 대상 클럽 정보 카드 ── --%>
    <div class="db-club-card">
        <div class="db-club-logo">
		    <c:choose>
		        <c:when test="${not empty club.photo}">
		
		            <c:choose>
		                <%-- 외부 URL --%>
		                <c:when test="${fn:startsWith(club.photo, 'http://') or fn:startsWith(club.photo, 'https://')}">
		                    <c:set var="disbandClubPhotoSrc" value="${club.photo}" />
		                </c:when>
		
		                <%-- /upload/a.png, /uploads/club/a.png --%>
		                <c:when test="${fn:startsWith(club.photo, '/')}">
		                    <c:set var="disbandClubPhotoSrc" value="${ctx}${club.photo}" />
		                </c:when>
		
		                <%-- upload/a.png, uploads/club/a.png --%>
		                <c:when test="${fn:startsWith(club.photo, 'upload/') or fn:startsWith(club.photo, 'uploads/')}">
		                    <c:set var="disbandClubPhotoSrc" value="${ctx}/${club.photo}" />
		                </c:when>
		
		                <%-- 파일명만 있는 경우 --%>
		                <c:otherwise>
		                    <c:set var="disbandClubPhotoSrc" value="${ctx}/upload/${club.photo}" />
		                </c:otherwise>
		            </c:choose>
		
		            <img src="${disbandClubPhotoSrc}"
		                 alt="${club.name}"
		                 class="db-logo-img"
		                 onerror="this.remove();this.parentElement.textContent='⚽';">
		
		        </c:when>
		        <c:otherwise>
		            <span class="db-logo-initial">
		                <c:choose>
		                    <c:when test="${not empty club.name}">
		                        <c:out value="${fn:substring(club.name, 0, 1)}" />
		                    </c:when>
		                    <c:otherwise>?</c:otherwise>
		                </c:choose>
		            </span>
		        </c:otherwise>
		    </c:choose>
		</div>
        <div class="db-club-info">
            <div class="db-club-name">${club.name}</div>
            <div class="db-club-meta">
                ${club.region} · 팀원 ${memberCount}명 · 창설일 ${club.created_at}
            </div>
        </div>
        <div class="db-club-status">
            <span class="db-status-badge db-status-danger">해체 예정</span>
        </div>
    </div>

    <%-- ── 해체 확인 폼 ── --%>
    <form class="db-form" id="disbandForm" method="post"
          action="${ctx}/user/team/disband.do">

        <input type="hidden" name="club_num" value="${club.club_num}">

        <%-- Step 1. 클럽명 재입력 --%>
        <div class="db-step">
            <div class="db-step-num">1</div>
            <div class="db-step-body">
                <label class="db-label" for="confirmName">
                    클럽명을 정확히 입력하여 확인해 주세요
                </label>
                <div class="db-name-hint">
                    "<strong id="targetName"><c:out value="${club.name}"/></strong>" 을(를) 입력하세요
                </div>
                <input class="db-input" type="text" id="confirmName" name="confirmName"
                       autocomplete="off" placeholder="클럽명 입력">
                <div class="db-msg" id="nameMsg"></div>
            </div>
        </div>

        <%-- Step 2. 비밀번호 입력 --%>
        <div class="db-step" id="step2" style="opacity:.35;pointer-events:none;">
            <div class="db-step-num">2</div>
            <div class="db-step-body">
                <label class="db-label" for="passwd">
                    본인 확인을 위해 비밀번호를 입력하세요
                </label>
                <input class="db-input" type="password" id="passwd" name="passwd"
                       autocomplete="current-password" placeholder="비밀번호">
                <div class="db-msg" id="passwdMsg"></div>
            </div>
        </div>

        <%-- 버튼 --%>
        <div class="db-actions">
            <a href="${ctx}/user/team/detail.do?club_num=${club.club_num}"
               class="db-btn db-btn-cancel">취소</a>
            <button type="submit" class="db-btn db-btn-danger" id="submitBtn" disabled>
                클럽 해체
            </button>
        </div>

        <p class="db-final-warn">
            위 내용을 모두 확인했으며, 클럽 해체가 <strong>영구적이고 되돌릴 수 없음</strong>을 이해합니다.
        </p>

    </form>

</div><%-- /db-wrap --%>

<%-- ── CSS (인라인 — club-disband.css 에 옮겨도 됨) ── --%>
<style>
/* ─ 빨간 반전 타이틀 ─ */
.pg-title .invert-red {
    background: var(--bs-red);
    color: var(--bs-white);
    padding: 0 6px;
}

/* ─ 전체 래퍼 ─ */
.db-wrap {
    max-width: 640px;
    margin: 0 auto;
}

/* ─ 경고 박스 ─ */
.db-warning-box {
    background: rgba(255,51,51,.07);
    border: 1px solid rgba(255,51,51,.35);
    border-left: 4px solid var(--bs-red);
    padding: 18px 20px;
    margin-bottom: 20px;
}

.db-warning-head {
    display: flex;
    align-items: center;
    gap: 8px;
    margin-bottom: 12px;
}

.db-warning-icon {
    font-size: 18px;
    color: var(--bs-red);
}

.db-warning-title {
    font-family: var(--bs-font-heading);
    font-weight: 700;
    font-size: 14px;
    letter-spacing: .5px;
    color: var(--bs-white);
}

.db-warning-list {
    list-style: none;
    padding: 0;
    margin: 0;
    display: flex;
    flex-direction: column;
    gap: 6px;
}

.db-warning-list li {
    font-size: 13px;
    color: var(--bs-gray-60);
    padding-left: 16px;
    position: relative;
    line-height: 1.6;
}

.db-warning-list li::before {
    content: '·';
    position: absolute;
    left: 4px;
    color: var(--bs-gray-80);
}

.db-warning-list li.danger { color: #ff9999; }
.db-warning-list li.danger::before { color: var(--bs-red); }
.db-warning-list strong { color: var(--bs-white); }

/* ─ 클럽 정보 카드 ─ */
.db-club-card {
    display: flex;
    align-items: center;
    gap: 16px;
    background: var(--bs-black-90);
    border: 1px solid var(--bs-border);
    padding: 16px 18px;
    margin-bottom: 24px;
}

.db-club-logo {
    width: 56px;
    height: 56px;
    border-radius: 50%;
    background: var(--bs-black-60);
    border: 1px solid var(--bs-border-hi);
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
    overflow: hidden;
}

.db-logo-img {
    width: 100%;
    height: 100%;
    object-fit: cover;
}

.db-logo-initial {
    font-family: var(--bs-font-display);
    font-size: 22px;
    color: var(--bs-gray-80);
}

.db-club-info { flex: 1; min-width: 0; }

.db-club-name {
    font-family: var(--bs-font-heading);
    font-weight: 700;
    font-size: 16px;
    letter-spacing: .5px;
    color: var(--bs-white);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.db-club-meta {
    font-family: var(--bs-font-mono);
    font-size: 11px;
    color: var(--bs-gray-80);
    margin-top: 4px;
}

.db-status-badge {
    font-family: var(--bs-font-mono);
    font-size: 10px;
    letter-spacing: 1px;
    padding: 4px 10px;
    border: 1px solid;
    white-space: nowrap;
}

.db-status-danger {
    border-color: var(--bs-red);
    color: var(--bs-red);
    background: rgba(255,51,51,.08);
}

/* ─ 폼 ─ */
.db-form {
    display: flex;
    flex-direction: column;
    gap: 0;
}

/* ─ 단계 ─ */
.db-step {
    display: flex;
    gap: 16px;
    padding: 20px;
    background: var(--bs-black-90);
    border: 1px solid var(--bs-border);
    border-bottom: none;
    transition: opacity .2s;
}

.db-step:last-of-type { border-bottom: 1px solid var(--bs-border); }

.db-step-num {
    width: 26px;
    height: 26px;
    border-radius: 50%;
    background: var(--bs-black-60);
    border: 1px solid var(--bs-border-hi);
    color: var(--bs-gray-80);
    font-family: var(--bs-font-mono);
    font-size: 12px;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
    margin-top: 2px;
}

.db-step.active .db-step-num {
    background: var(--bs-red);
    border-color: var(--bs-red);
    color: var(--bs-white);
}

.db-step-body { flex: 1; }

.db-label {
    display: block;
    font-family: var(--bs-font-mono);
    font-size: 11px;
    letter-spacing: 1.2px;
    text-transform: uppercase;
    color: var(--bs-gray-60);
    margin-bottom: 10px;
}

.db-name-hint {
    font-size: 12px;
    color: var(--bs-gray-80);
    margin-bottom: 10px;
    padding: 8px 12px;
    background: var(--bs-black-80);
    border-left: 2px solid var(--bs-border-hi);
}

.db-name-hint strong { color: var(--bs-white); font-family: var(--bs-font-mono); }

.db-input {
    width: 100%;
    height: 42px;
    padding: 0 14px;
    background: var(--bs-black-80);
    border: 1px solid var(--bs-border);
    border-bottom: 2px solid var(--bs-border-hi);
    color: var(--bs-white);
    font-family: var(--bs-font-body);
    font-size: 14px;
    outline: none;
    transition: border-bottom-color .15s;
}

.db-input:focus { border-bottom-color: var(--bs-red); }

.db-input.ok  { border-bottom-color: var(--bs-green); }
.db-input.err { border-bottom-color: var(--bs-red); }

.db-msg {
    font-family: var(--bs-font-mono);
    font-size: 11px;
    margin-top: 6px;
    letter-spacing: .3px;
    min-height: 16px;
}

.db-msg.ok  { color: var(--bs-green); }
.db-msg.err { color: var(--bs-red); }

/* ─ 버튼 ─ */
.db-actions {
    display: flex;
    gap: 12px;
    justify-content: flex-end;
    margin-top: 24px;
    margin-bottom: 12px;
}

.db-btn {
    height: 48px;
    min-width: 140px;
    padding: 0 28px;
    font-family: var(--bs-font-heading);
    font-weight: 800;
    font-size: 14px;
    letter-spacing: 1.5px;
    text-transform: uppercase;
    cursor: pointer;
    border: 1px solid;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    transition: all .15s;
    text-decoration: none;
}

.db-btn-cancel {
    background: transparent;
    border-color: var(--bs-border-hi);
    color: var(--bs-gray-60);
}

.db-btn-cancel:hover {
    border-color: var(--bs-white);
    color: var(--bs-white);
}

.db-btn-danger {
    background: var(--bs-red);
    border-color: var(--bs-red);
    color: var(--bs-white);
}

.db-btn-danger:hover:not(:disabled) { background: #e60000; border-color: #e60000; }

.db-btn-danger:disabled {
    opacity: .35;
    cursor: not-allowed;
}

.db-btn-danger:active:not(:disabled) { transform: scale(.98); }

/* ─ 최종 안내 문구 ─ */
.db-final-warn {
    font-size: 12px;
    color: var(--bs-gray-80);
    text-align: center;
    line-height: 1.7;
}

.db-final-warn strong { color: var(--bs-white); }

/* ── 가독성 보강: 클럽 해체 화면 전용 텍스트 스타일 ── */
.db-page-header .pg-eyebrow {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 13px;
    font-weight: 800;
    letter-spacing: .04em;
    color: #FF8A8A;
}

.db-page-header .pg-title {
    color: #FFFFFF;
}

.db-page-header .pg-desc {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 16px;
    font-weight: 600;
    line-height: 1.7;
    color: #DCDCDC;
}

.db-wrap {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    color: #F2F2F2;
}

.db-warning-box,
.db-club-card,
.db-form {
    word-break: keep-all;
}

.db-warning-title {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 18px;
    font-weight: 800;
    letter-spacing: 0;
    color: #FFF7F7;
}

.db-warning-icon {
    font-size: 22px;
}

.db-warning-list {
    gap: 9px;
}

.db-warning-list li {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 15px;
    font-weight: 500;
    line-height: 1.75;
    color: #EDEDED;
}

.db-warning-list li::before {
    color: #FF7777;
    font-size: 18px;
    top: -1px;
}

.db-warning-list li.danger {
    color: #FFD6D6;
    font-weight: 700;
}

.db-warning-list strong {
    color: #FFFFFF;
    font-weight: 800;
}

.db-club-name {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 20px;
    font-weight: 800;
    letter-spacing: -0.2px;
    color: #FFFFFF;
}

.db-club-meta {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 14px;
    font-weight: 500;
    line-height: 1.6;
    color: #D6D6D6;
}

.db-status-badge {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 12px;
    font-weight: 800;
    letter-spacing: 0;
    color: #FFB8B8;
}

.db-step-num {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 14px;
    font-weight: 800;
    color: #D8D8D8;
}

.db-label {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 15px;
    font-weight: 800;
    letter-spacing: -0.1px;
    text-transform: none;
    color: #F2F2F2;
}

.db-name-hint {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 14px;
    font-weight: 500;
    line-height: 1.65;
    color: #DCDCDC;
}

.db-name-hint strong {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 15px;
    font-weight: 800;
    color: #FFFFFF;
}

.db-input {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 16px;
    font-weight: 600;
    color: #FFFFFF;
}

.db-input::placeholder {
    color: #8F8F8F;
    font-weight: 500;
}

.db-msg {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 13px;
    font-weight: 700;
    letter-spacing: 0;
    line-height: 1.5;
}

.db-msg.ok {
    color: #48E37A;
}

.db-msg.err {
    color: #FF8A8A;
}

.db-btn {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 15px;
    font-weight: 900;
    letter-spacing: 0;
    text-transform: none;
}

.db-btn-cancel {
    color: #D8D8D8;
}

.db-btn-danger {
    color: #FFFFFF;
}

.db-final-warn {
    font-family: "Pretendard", "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", var(--bs-font-body), sans-serif;
    font-size: 14px;
    font-weight: 500;
    line-height: 1.75;
    color: #D2D2D2;
}

.db-final-warn strong {
    color: #FFFFFF;
    font-weight: 800;
}

@media (max-width: 640px) {
    .db-actions { flex-direction: column-reverse; }
    .db-btn { width: 100%; }
    .db-club-card { flex-wrap: wrap; }
}
</style>

<%-- ── JavaScript ── --%>
<script>
(function () {
    var TARGET_NAME = '<c:out value="${club.name}" escapeXml="false"/>'.replace(/'/g, "\\'");

    document.addEventListener('DOMContentLoaded', function () {

        var nameInput  = document.getElementById('confirmName');
        var nameMsg    = document.getElementById('nameMsg');
        var step2      = document.getElementById('step2');
        var passwdMsg  = document.getElementById('passwdMsg');
        var submitBtn  = document.getElementById('submitBtn');
        var step1Num   = document.querySelector('#disbandForm .db-step:first-of-type .db-step-num');

        var nameOk  = false;

        /* ── Step 1: 클럽명 실시간 검증 ─────────────────────── */
        nameInput.addEventListener('input', function () {
            var v = nameInput.value;

            if (v === TARGET_NAME) {
                nameOk = true;
                nameInput.className = 'db-input ok';
                nameMsg.textContent = '클럽명이 일치합니다.';
                nameMsg.className   = 'db-msg ok';

                /* Step 2 활성화 */
                step2.style.opacity       = '1';
                step2.style.pointerEvents = 'auto';
                step2.classList.add('active');
                step1Num && step1Num.parentElement.classList.add('active');

                updateSubmitState();
            } else {
                nameOk = false;
                nameInput.className = v.length > 0 ? 'db-input err' : 'db-input';
                nameMsg.textContent = v.length > 0 ? '클럽명이 일치하지 않습니다.' : '';
                nameMsg.className   = 'db-msg err';

                step2.style.opacity       = '.35';
                step2.style.pointerEvents = 'none';
                step2.classList.remove('active');

                submitBtn.disabled = true;
            }
        });

        /* ── Step 2: 비밀번호 입력 시 버튼 활성화 ───────────── */
        var passwdInput = document.getElementById('passwd');
        passwdInput.addEventListener('input', updateSubmitState);

        function updateSubmitState() {
            submitBtn.disabled = !(nameOk && passwdInput.value.length >= 4);
        }

        /* ── 폼 제출 전 최종 검증 ────────────────────────────── */
        document.getElementById('disbandForm').addEventListener('submit', function (e) {
            if (!nameOk) {
                e.preventDefault();
                nameInput.focus();
                return;
            }
            if (passwdInput.value.trim().length === 0) {
                e.preventDefault();
                passwdMsg.textContent = '비밀번호를 입력하세요.';
                passwdMsg.className   = 'db-msg err';
                passwdInput.focus();
                return;
            }
        });

    });
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp"%>
