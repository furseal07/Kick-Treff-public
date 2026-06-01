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
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="club-info" />
<c:set var="pageCss"    value="club-update.css?v=7" />
<c:set var="ctx"        value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header.jsp"%>

<c:set var="clubInitial" value="K" />
<c:if test="${not empty club.name}">
  <c:set var="clubInitial" value="${fn:substring(club.name, 0, 1)}" />
</c:if>

<c:set var="clubPhotoSrc" value="" />
<c:if test="${not empty club.photo}">
  <c:choose>
    <c:when test="${fn:startsWith(club.photo, 'http://') or fn:startsWith(club.photo, 'https://')}">
      <c:set var="clubPhotoSrc" value="${club.photo}" />
    </c:when>
    <c:when test="${fn:startsWith(club.photo, '/')}">
      <c:set var="clubPhotoSrc" value="${ctx}${club.photo}" />
    </c:when>
    <c:when test="${fn:startsWith(club.photo, 'upload/') or fn:startsWith(club.photo, 'uploads/')}">
      <c:set var="clubPhotoSrc" value="${ctx}/${club.photo}" />
    </c:when>
    <c:otherwise>
      <c:set var="clubPhotoSrc" value="${ctx}/upload/${club.photo}" />
    </c:otherwise>
  </c:choose>
</c:if>

<div class="cu-page tf-page">

  <section class="cu-hero tf-hero">
    <div class="cu-hero-main">
      <div class="cu-eyebrow">CLUB LEADER TRANSFER</div>

      <h1 class="cu-title tf-title">
        팀장 <span>권한 양도</span>
      </h1>

      <p class="cu-desc">
        현재 클럽의 팀장 권한을 다른 팀원에게 이양합니다.
        양도 완료 후에는 본인이 일반 팀원으로 전환되며, 되돌리려면 새 팀장이 다시 권한을 양도해야 합니다.
      </p>

      <div class="cu-hero-tags">
        <span class="cu-hero-tag">
          <span class="cu-tag-key">클럽</span>
          <strong><c:out value="${club.name}" /></strong>
        </span>

        <span class="cu-hero-sep">/</span>

        <span class="cu-hero-tag">
          <span class="cu-tag-key">현재 팀원</span>
          <strong><c:out value="${memberCount}" />명</strong>
        </span>

        <span class="cu-hero-sep">/</span>

        <span class="cu-hero-tag tf-transfer-tag">
          <span class="cu-tag-key">양도 가능</span>
          <strong><c:out value="${fn:length(memberList)}" />명</strong>
        </span>
      </div>
    </div>

    <div class="cu-hero-card">
      <c:choose>
        <c:when test="${not empty clubPhotoSrc}">
          <div class="cu-hero-logo image"
               style="background-image:url('${clubPhotoSrc}');"></div>
        </c:when>
        <c:otherwise>
          <div class="cu-hero-logo">
            <c:out value="${clubInitial}" />
          </div>
        </c:otherwise>
      </c:choose>

      <div class="cu-hero-club-name">
        <c:out value="${club.name}" />
      </div>

      <div class="cu-hero-mode tf-hero-mode">
        권한 양도 모드
      </div>
    </div>
  </section>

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
  <section class="cu-panel tf-empty-panel">
    <div class="tf-empty-icon">👥</div>

    <h2 class="tf-empty-title">양도할 팀원이 없습니다</h2>

    <p class="tf-empty-desc">
      팀장 권한을 양도하려면 본인을 제외한 소속 팀원이 1명 이상 있어야 합니다.
      팀원을 추가한 후 다시 시도하거나, 클럽 해체를 진행해 주세요.
    </p>

    <div class="tf-empty-actions">
      <a href="${ctx}/user/team/detail.do?club_num=${club.club_num}"
         class="cu-btn cu-btn-cancel">
        클럽 정보로
      </a>

      <a href="${ctx}/user/team/disbandForm.do?club_num=${club.club_num}"
         class="cu-btn tf-btn-danger">
        클럽 해체
      </a>
    </div>
  </section>
</c:if>

<%-- ── 팀원 있을 때 ── --%>
<c:if test="${not empty memberList}">

  <div class="tf-transfer-layout">

    <%-- 왼쪽 안내 컬럼 --%>
    <aside class="cu-col cu-col-left">

      <section class="cu-panel cu-panel--guide tf-guide-panel">
        <div class="cu-panel-head">
          <div class="cu-panel-title">양도 안내</div>
        </div>

        <div class="cu-panel-body">
          <ul class="cu-guide-list tf-guide-list">
            <li>권한 양도 즉시 현재 팀장은 일반 팀원으로 전환됩니다.</li>
            <li>새 팀장은 팀 정보 수정, 팀원 관리, 매치 개설 등 모든 팀장 권한을 갖습니다.</li>
            <li>양도 완료 후 되돌리려면 새 팀장이 다시 권한을 양도해야 합니다.</li>
            <li>보안을 위해 현재 비밀번호를 다시 입력해야 합니다.</li>
          </ul>
        </div>
      </section>

      <section class="cu-panel tf-current-panel">
        <div class="cu-panel-head">
          <div class="cu-panel-title">현재 클럽</div>
        </div>

        <div class="cu-panel-body">
          <div class="tf-current-club">
            <c:choose>
              <c:when test="${not empty clubPhotoSrc}">
                <div class="tf-current-logo image"
                     style="background-image:url('${clubPhotoSrc}');"></div>
              </c:when>
              <c:otherwise>
                <div class="tf-current-logo">
                  <c:out value="${clubInitial}" />
                </div>
              </c:otherwise>
            </c:choose>

            <div class="tf-current-info">
              <strong><c:out value="${club.name}" /></strong>
              <span>팀원 <c:out value="${memberCount}" />명</span>
              <span>양도 가능 팀원 <c:out value="${fn:length(memberList)}" />명</span>
            </div>
          </div>
        </div>
      </section>

      <section class="cu-panel tf-warning-panel">
        <div class="cu-panel-head">
          <div class="cu-panel-title">중요 확인</div>
        </div>

        <div class="cu-panel-body">
          <div class="tf-warning-copy">
            <strong>되돌릴 수 없는 작업입니다.</strong>
            <p>
              선택한 팀원에게 팀장 권한이 즉시 이전됩니다.
              제출 전 선택한 팀원과 비밀번호를 다시 확인하세요.
            </p>
          </div>
        </div>
      </section>

    </aside>

    <%-- 오른쪽 입력 컬럼 --%>
    <form id="transferForm"
          class="cu-col cu-col-right tf-transfer-form"
          method="post"
          action="${ctx}/user/team/transfer.do">

      <input type="hidden" name="club_num" value="${club.club_num}">
      <input type="hidden" name="targetUserNum" id="targetUserNum" value="">

      <%-- Step 1. 팀원 선택 --%>
      <section class="cu-panel tf-panel tf-panel--select">
        <div class="cu-panel-head tf-panel-head">
          <div class="cu-panel-title">
            새 팀장 선택
          </div>
          <span class="tf-panel-sub">
            <c:out value="${fn:length(memberList)}" />명 중 선택
          </span>
        </div>

        <div class="cu-panel-body tf-panel-body">

          <div class="tf-selected-banner" id="selectedBanner" style="display:none;">
            <span class="tf-selected-label">선택된 팀장</span>
            <span class="tf-selected-name" id="selectedName"></span>
            <span class="tf-selected-arrow">→</span>
            <span class="tf-selected-badge">NEW LEADER</span>
          </div>

          <div class="tf-member-grid">
            <c:forEach var="m" items="${memberList}">
              <div class="tf-member-card"
                   id="card-${m.userNum}"
                   data-nickname="<c:out value='${m.nickname}' />"
                   onclick="selectMember(${m.userNum}, this.dataset.nickname)">

                <div class="tf-member-check" id="check-${m.userNum}">✓</div>

                <div class="tf-member-avatar">
                  <c:choose>
                    <c:when test="${not empty m.profileImage}">

                      <c:choose>
                        <c:when test="${fn:startsWith(m.profileImage, 'http://') or fn:startsWith(m.profileImage, 'https://')}">
                          <c:set var="transferProfileSrc" value="${m.profileImage}" />
                        </c:when>
                        <c:when test="${fn:startsWith(m.profileImage, '/')}">
                          <c:set var="transferProfileSrc" value="${ctx}${m.profileImage}" />
                        </c:when>
                        <c:when test="${fn:startsWith(m.profileImage, 'upload/') or fn:startsWith(m.profileImage, 'uploads/')}">
                          <c:set var="transferProfileSrc" value="${ctx}/${m.profileImage}" />
                        </c:when>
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
                        <c:out value="${fn:substring(m.nickname, 0, 1)}" />
                      </span>
                    </c:otherwise>
                  </c:choose>
                </div>

                <div class="tf-member-name">
                  <c:out value="${m.nickname}" />
                </div>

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

          <div class="tf-msg tf-msg--err" id="memberMsg"></div>
        </div>
      </section>

      <%-- Step 2. 비밀번호 확인 --%>
      <section class="cu-panel tf-panel tf-panel--locked" id="step2Panel">
        <div class="cu-panel-head tf-panel-head">
          <div class="cu-panel-title">
            비밀번호 확인
          </div>
        </div>

        <div class="cu-panel-body tf-panel-body">
          <div class="cu-field">
            <label class="cu-label" for="passwd">
              현재 비밀번호 <span class="cu-req">*</span>
            </label>

            <input class="cu-input"
                   type="password"
                   id="passwd"
                   name="passwd"
                   autocomplete="current-password"
                   placeholder="권한 양도를 위해 현재 비밀번호를 입력하세요">

            <div class="tf-msg" id="passwdMsg"></div>
          </div>
        </div>
      </section>

      <div class="cu-actions tf-actions">
        <a href="${ctx}/user/team/detail.do?club_num=${club.club_num}"
           class="cu-btn cu-btn-cancel">
          취소
        </a>

        <button type="submit"
                class="cu-btn tf-btn-transfer"
                id="submitBtn"
                disabled>
          권한 양도
        </button>
      </div>

      <p class="tf-final-warn">
        위 내용을 확인했으며, 팀장 권한 양도가
        <strong>즉시 처리되고 되돌릴 수 없음</strong>을 이해합니다.
      </p>

    </form>

  </div>

</c:if>

</div><%-- /tf-wrap --%>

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
                memberMsg.className   = 'tf-msg tf-msg--err';
                return;
            }
            if (!passwdInput || passwdInput.value.trim().length === 0) {
                e.preventDefault();
                document.getElementById('passwdMsg').textContent = '비밀번호를 입력하세요.';
                document.getElementById('passwdMsg').className   = 'tf-msg tf-msg--err';
                passwdInput.focus();
            }
        });
    }
})();
</script>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp"%>
