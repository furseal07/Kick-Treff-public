<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   USR-MYP-01 · users/myPage.jsp
   마이페이지 프로필 조회
   URL: /user/mypage.do
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="마이페이지" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="mypage" />
<c:set var="pageCss"    value="mypage.css?v=5" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<c:set var="profileInitial" value="K" />
<c:if test="${not empty mypage.nickname}">
  <c:set var="profileInitial" value="${fn:substring(mypage.nickname, 0, 1)}" />
</c:if>

<c:set var="mypTierLabel" value="${mypage.tierLabel}" />
<c:if test="${empty mypTierLabel}">
  <c:set var="mypTierLabel" value="UNRANKED" />
</c:if>

<c:set var="mypPrimaryPosition" value="${mypage.primaryPosition}" />
<c:if test="${empty mypPrimaryPosition}">
  <c:set var="mypPrimaryPosition" value="미설정" />
</c:if>

<c:set var="mypClubName" value="${mypage.clubName}" />
<c:if test="${empty mypClubName}">
  <c:set var="mypClubName" value="소속 클럽 없음" />
</c:if>

<div class="myp-page">

  <%-- 헤더 --%>
  <section class="myp-hero">
    <div class="myp-hero-main">
      <div class="myp-eyebrow">MY PAGE</div>
      <h1 class="myp-title">
        <span class="hl"><c:out value="${mypage.nickname}"/></span> 님의 프로필
      </h1>
      <p class="myp-desc">
        가입 정보, 포지션, 소속 클럽, 개인 누적 스탯을 확인합니다.
      </p>

		<div class="myp-tags myp-hero-tags">
		  <span class="myp-tag myp-tier-tag tier-${fn:toLowerCase(mypTierLabel)}">
		    <c:out value="${mypTierLabel}" />
		  </span>
		
		  <span class="myp-hero-sep">/</span>
		
		  <span class="myp-tag myp-profile-chip">
		    <span class="myp-tag-key">주포지션 :</span>
		    <strong class="myp-tag-value"><c:out value="${mypPrimaryPosition}" /></strong>
		  </span>
		
		  <span class="myp-hero-sep">/</span>
		
		  <span class="myp-tag myp-club-chip">
		    <strong class="myp-tag-value"><c:out value="${mypClubName}" /></strong>
		  </span>
		</div>		
				
    </div>

    <div class="myp-profile-card">
      <c:choose>
        <c:when test="${not empty mypage.profileImage}">
          <div class="myp-avatar image" style="background-image:url('${ctx}${mypage.profileImage}')"></div>
        </c:when>
        <c:otherwise>
          <div class="myp-avatar"><c:out value="${profileInitial}"/></div>
        </c:otherwise>
      </c:choose>
      <div class="myp-profile-name"><c:out value="${mypage.nickname}"/></div>
      <div class="myp-profile-id">@<c:out value="${mypage.loginId}"/></div>
      <div class="myp-profile-role"><c:out value="${mypage.roleLabel}"/></div>
    </div>
  </section>

  <%-- 빠른 액션 --%>
  <section class="myp-actions">
    <a class="myp-action primary" href="${ctx}/user/mypage/updateForm.do">
      <span class="ic">✎</span>
      <span>프로필 수정</span>
    </a>
    <a class="myp-action" href="${ctx}/users/mypage/passwordForm.do">
      <span class="ic">🔒</span>
      <span>비밀번호 변경</span>
    </a>
    <a class="myp-action" href="${ctx}/user/mypage/stats.do">
      <span class="ic">📊</span>
      <span>개인 스탯</span>
    </a>
    <button type="button" class="myp-action danger" id="openWithdrawModal">
	    <span class="ic">⛔</span>
	    <span>회원 탈퇴</span>
	</button>
  </section>

  <%-- 본문 2단 --%>
  <section class="myp-grid">

    <div class="myp-left">
      <div class="myp-panel">
        <div class="myp-panel-head">
          <div class="myp-panel-title">기본 정보</div>
        </div>
        <div class="myp-info-list">
          <div class="myp-info-row">
            <div class="label">아이디</div>
            <div class="value mono"><c:out value="${mypage.loginId}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">이름</div>
            <div class="value"><c:out value="${mypage.name}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">닉네임</div>
            <div class="value"><c:out value="${mypage.nickname}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">성별</div>
            <div class="value"><c:out value="${mypage.genderLabel}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">생년월일</div>
            <div class="value">
              <fmt:formatDate value="${mypage.birthDate}" pattern="yyyy.MM.dd"/>
            </div>
          </div>
          <div class="myp-info-row">
            <div class="label">가입일</div>
            <div class="value">
              <fmt:formatDate value="${mypage.createdAt}" pattern="yyyy.MM.dd"/>
            </div>
          </div>
        </div>
      </div>

      <div class="myp-panel">
        <div class="myp-panel-head">
          <div class="myp-panel-title">연락처 및 주소</div>
        </div>
        <div class="myp-info-list">
          <div class="myp-info-row">
            <div class="label">이메일</div>
            <div class="value"><c:out value="${mypage.email}"/></div>
          </div>
          <div class="myp-info-row">
            <div class="label">전화번호</div>
            <div class="value"><c:out value="${mypage.phone}"/></div>
          </div>
          <div class="myp-info-row address">
            <div class="label">주소</div>
            <div class="value">
              [<c:out value="${mypage.zipcode}"/>]
              <c:out value="${mypage.addressBasic}"/>
              <c:if test="${not empty mypage.addressDetail}">
                <br><span class="sub"><c:out value="${mypage.addressDetail}"/></span>
              </c:if>
            </div>
          </div>
        </div>
      </div>
    </div>

    <div class="myp-right">
      <div class="myp-panel">
        <div class="myp-panel-head">
          <div class="myp-panel-title">포지션</div>
        </div>
        <div class="position-box">
          <div class="pos-main">
            <div class="pos-label">주 포지션</div>
            <div class="pos-code"><c:out value="${mypage.primaryPosition}"/></div>
          </div>
          <div class="pos-sub">
            <div class="pos-label">부 포지션</div>
            <div class="pos-sub-text"><c:out value="${mypage.subPositionText}"/></div>
          </div>
        </div>
      </div>

      <div class="myp-panel">
        <div class="myp-panel-head">
          <div class="myp-panel-title">소속 클럽</div>
        </div>
        <c:choose>
          <c:when test="${not empty mypage.clubNum and mypage.clubNum > 0}">
            <a class="club-card" href="${ctx}/user/team/detail.do?club_num=${mypage.clubNum}">
				<c:set var="clubPhotoSrc" value="${ctx}/images/default-club.svg" />
				
				<c:if test="${not empty mypage.clubPhoto}">
				  <c:choose>
				    <c:when test="${fn:startsWith(mypage.clubPhoto, 'http://') or fn:startsWith(mypage.clubPhoto, 'https://')}">
				      <c:set var="clubPhotoSrc" value="${mypage.clubPhoto}" />
				    </c:when>
				
				    <c:when test="${fn:startsWith(mypage.clubPhoto, '/')}">
				      <c:set var="clubPhotoSrc" value="${ctx}${mypage.clubPhoto}" />
				    </c:when>
				
				    <c:when test="${fn:startsWith(mypage.clubPhoto, 'upload/') or fn:startsWith(mypage.clubPhoto, 'uploads/')}">
				      <c:set var="clubPhotoSrc" value="${ctx}/${mypage.clubPhoto}" />
				    </c:when>
				
				    <c:otherwise>
				      <c:set var="clubPhotoSrc" value="${ctx}/upload/${mypage.clubPhoto}" />
				    </c:otherwise>
				  </c:choose>
				</c:if>
				
				<div class="club-logo">
				  <img class="club-logo-img"
				       src="${clubPhotoSrc}"
				       alt="${fn:escapeXml(mypage.clubName)} 로고"
				       onerror="this.onerror=null; this.src='${ctx}/images/default-club.svg';">
				</div>
              <div class="club-body">
                <div class="club-name"><c:out value="${mypage.clubName}"/></div>
                <div class="club-meta">
                  <span><c:out value="${mypage.clubRegion}"/></span>
                  <span>·</span>
                  <span><c:out value="${mypage.clubRoleLabel}"/></span>
                </div>
              </div>
              <div class="club-arrow">›</div>
            </a>
          </c:when>
          <c:otherwise>
            <div class="myp-empty mini">
              <div class="empty-icon">?</div>
              <div class="empty-title">소속 클럽 없음</div>
              <div class="empty-desc">클럽을 찾거나 새 클럽을 생성해보세요.</div>
              <div class="empty-actions">
                <a href="${ctx}/user/team/list.do">클럽 찾기</a>
                <a href="${ctx}/user/team/createForm.do">클럽 생성</a>
              </div>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </section>

  <%-- 스탯 --%>
  <section class="myp-stat-panel">
    <div class="myp-panel-head">
      <div class="myp-panel-title">개인 종합 스탯</div>
      <a class="myp-more" href="${ctx}/user/mypage/stats.do">상세 스탯 →</a>
    </div>

    <div class="myp-stats">
      <div class="myp-stat">
        <div class="stat-label">경기 수</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.playedCount}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">승률</div>
        <div class="stat-value lime">${mypage.winRate}<span>%</span></div>
        <div class="stat-sub">${mypage.winCount}승 ${mypage.drawCount}무 ${mypage.loseCount}패</div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">골</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.goalCount}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">어시스트</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.assistCount}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">MOM</div>
        <div class="stat-value amber"><fmt:formatNumber value="${mypage.momCount}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">매너점수</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.mannerScore}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">티어 점수</div>
        <div class="stat-value"><fmt:formatNumber value="${mypage.tierScore}" pattern="#,###"/></div>
      </div>
      <div class="myp-stat">
        <div class="stat-label">포인트</div>
        <div class="stat-value lime"><fmt:formatNumber value="${mypage.pointBalance}" pattern="#,###"/><span>P</span></div>
      </div>
    </div>
  </section>

  <section class="myp-guide">
    <div class="guide-item">
      <div class="guide-title">수정 가능 정보</div>
      <div class="guide-text">닉네임, 이메일, 전화번호, 주소, 프로필 이미지, 포지션은 프로필 수정에서 변경할 수 있습니다.</div>
    </div>
    <div class="guide-item">
      <div class="guide-title">수정 불가 정보</div>
      <div class="guide-text">이름, 아이디, 가입일, 티어 점수는 직접 수정할 수 없습니다.</div>
    </div>
    <div class="guide-item">
      <div class="guide-title">스탯 기준</div>
      <div class="guide-text">참석 상태의 완료 경기와 심판 기록 데이터를 기준으로 집계합니다.</div>
    </div>
  </section>
  
    <%-- 회원 탈퇴 모달 : 1단계 화면/프론트 검증 --%>
    <c:set var="withdrawBlocked" value="${empty withdrawalInfo || withdrawalInfo.withdrawBlocked}" />
	  <div class="withdraw-modal" id="withdrawModal" aria-hidden="true">
	    <div class="withdraw-modal-backdrop" data-close="withdraw"></div>
	
	    <div class="withdraw-modal-card" role="dialog" aria-modal="true" aria-labelledby="withdrawTitle">
	      <button type="button" class="withdraw-close" data-close="withdraw" aria-label="닫기">×</button>
	
	      <div class="withdraw-head">
	        <div class="withdraw-eyebrow">USR-MYP-03 · ACCOUNT WITHDRAWAL</div>
	        <h2 id="withdrawTitle">회원 탈퇴</h2>
	        <p>
	          회원 탈퇴는 실제 데이터를 삭제하지 않고 계정 상태를
	          <strong>DELETED</strong>로 변경하는 Soft Delete 방식으로 처리됩니다.
	          경기 기록은 보존되고, 닉네임은 탈퇴회원 형식으로 표시됩니다.
	        </p>
	      </div>
	
	      <div class="withdraw-warnings">
	        <c:if test="${not empty withdrawalInfo && withdrawalInfo.hasClub}">
			  <div class="withdraw-warning-item">
			    <span>TEAM</span>
			    <p>
			      현재 소속팀:
			      <strong><c:out value="${withdrawalInfo.clubName}"/></strong>
			      <c:choose>
			        <c:when test="${withdrawalInfo.clubLeader}">
			          <br>
			          팀장 계정은 바로 탈퇴할 수 없습니다.
			          먼저 팀장 권한을 다른 팀원에게 양도하거나 팀을 해체해야 합니다.
			        </c:when>
			        <c:otherwise>
			          <br>
			          일반 팀원은 회원 탈퇴 시 현재 소속팀에서도 자동 탈퇴 처리됩니다.
			        </c:otherwise>
			      </c:choose>
			    </p>
			  </div>
			</c:if>
			
			<c:if test="${not empty withdrawalInfo && withdrawalInfo.hasActiveMatches}">
			  <div class="withdraw-warning-item match">
			    <span>!</span>
			    <p>
			      참석 확정된 예정/진행 매치가
			      <strong>${withdrawalInfo.activeMatchCount}건</strong>
			      있습니다. 탈퇴를 계속하면 해당 참석 상태는 자동 취소됩니다.
			    </p>
			  </div>
			</c:if>
			
			<c:if test="${not empty withdrawalInfo && withdrawalInfo.refAccount}">
			  <div class="withdraw-warning-item match">
			    <span>REF</span>
			    <p>
			      심판 계정은 본인 탈퇴가 불가합니다.
			      관리자에게 계정 비활성화를 요청해야 합니다.
			    </p>
			  </div>
			</c:if>
			
			<c:if test="${not empty withdrawalInfo && withdrawalInfo.adminAccount}">
			  <div class="withdraw-warning-item match">
			    <span>ADM</span>
			    <p>
			      관리자 계정은 운영 안전상 본인 탈퇴가 불가합니다.
			    </p>
			  </div>
			</c:if>
	      </div>
	      
	      <c:if test="${withdrawBlocked}">
			  <div class="withdraw-blocked-box">
			    <div class="withdraw-blocked-title">
			      현재 계정은 바로 회원 탈퇴를 진행할 수 없습니다.
			    </div>
			
			    <c:choose>
			      <c:when test="${not empty withdrawalInfo && withdrawalInfo.clubLeader}">
			        <p>
			          팀장 계정은 팀장 권한을 다른 팀원에게 양도하거나, 팀을 해체한 후에만 회원 탈퇴가 가능합니다.
			          팀 기록과 경기 기록은 보존되므로, 아래 기능 중 하나를 먼저 처리해주세요.
			        </p>
			
			        <div class="withdraw-blocked-actions">
			          <a class="withdraw-link-btn"
			             href="${ctx}/user/team/transferForm.do?club_num=${withdrawalInfo.clubNum}">
			            팀장 권한 양도
			          </a>
			
			          <a class="withdraw-link-btn danger"
			             href="${ctx}/user/team/disbandForm.do?club_num=${withdrawalInfo.clubNum}">
			            팀 해체
			          </a>
			
			          <a class="withdraw-link-btn ghost"
			             href="${ctx}/user/team/members.do">
			            팀원 관리
			          </a>
			        </div>
			      </c:when>
			
			      <c:when test="${not empty withdrawalInfo && withdrawalInfo.refAccount}">
			        <p>
			          심판 계정은 본인 탈퇴가 불가합니다.
			          관리자에 의한 계정 비활성화 또는 삭제 처리가 필요합니다.
			        </p>
			
			        <div class="withdraw-blocked-actions">
			          <a class="withdraw-link-btn"
			             href="${ctx}/com/inquiry/inquiryWriteForm.do">
			            관리자에게 문의하기
			          </a>
			
			          <a class="withdraw-link-btn ghost"
			             href="${ctx}/ref/dashboard.do">
			            심판 대시보드로 이동
			          </a>
			        </div>
			      </c:when>
			
			      <c:when test="${not empty withdrawalInfo && withdrawalInfo.adminAccount}">
			        <p>
			          관리자 계정은 운영 안전상 본인 탈퇴가 불가합니다.
			          관리자 권한은 애플리케이션 내부에서 임의로 해제하지 않는 정책으로 처리합니다.
			        </p>
			
			        <div class="withdraw-blocked-actions">
			          <a class="withdraw-link-btn ghost"
			             href="${ctx}/adm/dashboard.do">
			            관리자 대시보드로 이동
			          </a>
			        </div>
			      </c:when>
			
			      <c:otherwise>
			        <p>
			          정상 상태의 계정만 회원 탈퇴를 진행할 수 있습니다.
			          다시 로그인하거나 관리자에게 문의해주세요.
			        </p>
			
			        <div class="withdraw-blocked-actions">
			          <a class="withdraw-link-btn"
			             href="${ctx}/com/inquiry/inquiryWriteForm.do">
			            관리자에게 문의하기
			          </a>
			        </div>
			      </c:otherwise>
			    </c:choose>
			  </div>
			</c:if>
	
	      <form class="withdraw-form" method="post" action="${ctx}/user/mypage/withdraw.do" id="withdrawForm">
	        <div class="withdraw-field">
	          <label for="withdrawPasswd">현재 비밀번호</label>
	          <input
				  type="password"
				  id="withdrawPasswd"
				  name="passwd"
				  autocomplete="current-password"
				  placeholder="현재 비밀번호를 입력하세요"
				  <c:if test="${withdrawBlocked}">disabled</c:if>
				  required>
	        </div>
	
	        <label class="withdraw-check">
	          <input type="checkbox" name="confirmPolicy" value="Y" <c:if test="${withdrawBlocked}">disabled</c:if> required>
	          <span>탈퇴 후 동일 ID 재가입이 불가하며, 경기 기록과 게시글 이력은 보존되는 것을 확인했습니다.</span>
	        </label>
	
	        <label class="withdraw-check">
	          <input type="checkbox" name="confirmPrivacy" value="Y" <c:if test="${withdrawBlocked}">disabled</c:if> required>
	          <span>이메일, 전화번호, 주소 등 개인 식별 정보가 마스킹되는 것에 동의합니다.</span>
	        </label>
	        
	        <c:if test="${not empty withdrawalInfo && withdrawalInfo.hasActiveMatches}">
			  <label class="withdraw-check">
			    <input type="checkbox" name="confirmMatches" value="Y" <c:if test="${withdrawBlocked}">disabled</c:if> required>
			    <span>
			      참석 확정된 예정/진행 매치 ${withdrawalInfo.activeMatchCount}건의 참석 상태가 자동 취소되는 것에 동의합니다.
			    </span>
			  </label>
			</c:if>
			
			<c:if test="${not empty withdrawalInfo && withdrawalInfo.clubLeader}">
			  <div class="withdraw-help" style="color:var(--bs-amber); margin-top:12px;">
			    팀장은 회원 탈퇴가 차단됩니다. 팀장 권한 양도 또는 팀 해체 후 다시 진행해주세요.
			  </div>
			</c:if>
			
			<c:if test="${not empty withdrawalInfo && withdrawalInfo.refAccount}">
			  <div class="withdraw-help" style="color:var(--bs-amber); margin-top:12px;">
			    심판 계정은 본인 탈퇴가 불가합니다. 관리자에게 비활성화를 요청해주세요.
			  </div>
			</c:if>
			
			<c:if test="${not empty withdrawalInfo && withdrawalInfo.adminAccount}">
			  <div class="withdraw-help" style="color:var(--bs-amber); margin-top:12px;">
			    관리자 계정은 본인 탈퇴가 불가합니다.
			  </div>
			</c:if>
	
	        <div class="withdraw-field">
	          <label for="withdrawConfirmText">최종 확인 문구</label>
	          <input
				  type="text"
				  id="withdrawConfirmText"
				  name="confirmText"
				  maxlength="20"
				  placeholder="탈퇴합니다"
				  autocomplete="off"
				  <c:if test="${withdrawBlocked}">disabled</c:if>
				  required>
	          <div class="withdraw-help">
	            정확히 <strong>탈퇴합니다</strong> 라고 입력해야 회원 탈퇴 처리 버튼이 활성화됩니다.
	          </div>
	        </div>
	
	        <div class="withdraw-actions">
	          <button type="button" class="withdraw-cancel" data-close="withdraw">취소</button>
	          <button
				  type="submit"
				  class="withdraw-submit"
				  id="withdrawSubmit"
				  disabled
				  <c:if test="${withdrawBlocked}">data-server-blocked="true"</c:if>>
				  <c:choose>
				    <c:when test="${withdrawBlocked}">
				      탈퇴 진행 불가
				    </c:when>
				    <c:otherwise>
				      회원 탈퇴 처리
				    </c:otherwise>
				  </c:choose>
				</button>
	        </div>
	      </form>
	    </div>
	  </div>
	
	  <script>
	  (function() {
	    const modal = document.getElementById('withdrawModal');
	    const openBtn = document.getElementById('openWithdrawModal');
	    const form = document.getElementById('withdrawForm');
	    const passwordInput = document.getElementById('withdrawPasswd');
	    const confirmTextInput = document.getElementById('withdrawConfirmText');
	    const submitBtn = document.getElementById('withdrawSubmit');
	
	    function isChecked(name) {
	      if (!form) return false;
	      const field = form.querySelector('input[name="' + name + '"]');
	      return field && field.checked;
	    }
	
	    function refreshSubmitState() {
	    	  if (!form || !submitBtn) return;

	    	  if (submitBtn.dataset.serverBlocked === 'true') {
	    	    submitBtn.disabled = true;
	    	    return;
	    	  }

	    	  const hasPassword = passwordInput && passwordInput.value.trim().length > 0;
	    	  const confirmTextOk = confirmTextInput && confirmTextInput.value.trim() === '탈퇴합니다';

	    	  let allChecked = isChecked('confirmPolicy') && isChecked('confirmPrivacy');

	    	  const matchCheck = form.querySelector('input[name="confirmMatches"]');
	    	  if (matchCheck) {
	    	    allChecked = allChecked && matchCheck.checked;
	    	  }

	    	  submitBtn.disabled = !(hasPassword && confirmTextOk && allChecked);
	    	}
	
	    function openModal() {
	      if (!modal) return;
	
	      modal.classList.add('is-open');
	      modal.setAttribute('aria-hidden', 'false');
	
	      refreshSubmitState();
	
	      if (passwordInput && !passwordInput.disabled) {
	    	  setTimeout(function() {
	    	    passwordInput.focus();
	    	  }, 50);
	    	}
	    }
	
	    function closeModal() {
	      if (!modal) return;
	
	      modal.classList.remove('is-open');
	      modal.setAttribute('aria-hidden', 'true');
	    }
	
	    if (openBtn) {
	      openBtn.addEventListener('click', openModal);
	    }
	
	    if (modal) {
	      modal.querySelectorAll('[data-close="withdraw"]').forEach(function(el) {
	        el.addEventListener('click', closeModal);
	      });
	    }
	
	    if (form) {
	      form.addEventListener('input', refreshSubmitState);
	      form.addEventListener('change', refreshSubmitState);
	
	      form.addEventListener('submit', function(event) {
	    	  refreshSubmitState();

	    	  if (submitBtn.dataset.serverBlocked === 'true') {
	    	    event.preventDefault();
	    	    alert('현재 계정은 바로 회원 탈퇴를 진행할 수 없습니다. 안내된 선행 작업을 먼저 처리해주세요.');
	    	    return;
	    	  }

	    	  if (submitBtn.disabled) {
	    	    event.preventDefault();
	    	    alert('회원 탈퇴 조건을 모두 확인해주세요.');
	    	    return;
	    	  }

	    	  if (!confirm('정말 회원 탈퇴를 진행하시겠습니까? 이 작업은 되돌릴 수 없습니다.')) {
	    	    event.preventDefault();
	    	  }
	    	});
	    }
	
	    document.addEventListener('keydown', function(event) {
	      if (event.key === 'Escape' && modal && modal.classList.contains('is-open')) {
	        closeModal();
	      }
	    });
	  })();
	  </script>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
