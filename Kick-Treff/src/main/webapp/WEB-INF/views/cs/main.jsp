<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="pageTitle" value="고객센터" />
<c:set var="activeNav" value="cs" />
<c:set var="pageCss" value="cs-main.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<section class="cs-page">

  <div class="cs-hero">
    <div class="cs-eyebrow">KICK-TREFF SUPPORT</div>
	<h1 class="cs-title cs-title-ko">고객센터</h1>
	<p class="cs-desc">
	  서비스 이용 중 궁금한 점이나 문제가 있다면 고객센터에서 공지사항, FAQ, 1:1 문의를 확인하세요.
	  팀 매칭, 클럽 관리, 경기 기록, 계정 관련 문의를 빠르게 도와드립니다.
	</p>
  </div>

  <div class="cs-card-grid">

    <a class="cs-card" href="${ctx}/com/notice/list.do">
      <div class="cs-card-icon">📢</div>
      <div class="cs-card-kicker">NOTICE</div>
      <h2 class="cs-card-title">공지사항</h2>
      <p class="cs-card-desc">
        서비스 업데이트, 점검 안내, 운영 정책 변경 등 중요한 소식을 확인합니다.
      </p>
      <span class="cs-card-link">공지사항으로 이동 →</span>
    </a>

    <a class="cs-card" href="${ctx}/com/faq/list.do">
      <div class="cs-card-icon">❓</div>
      <div class="cs-card-kicker">FAQ</div>
      <h2 class="cs-card-title">자주 묻는 질문</h2>
      <p class="cs-card-desc">
        회원가입, 팀 생성, 매치 신청, 경기 기록, 알림 등 자주 묻는 질문을 확인합니다.
      </p>
      <span class="cs-card-link">FAQ 확인하기 →</span>
    </a>

    <c:choose>
      <c:when test="${not empty sessionScope.user_num}">
        <a class="cs-card" href="${ctx}/com/inquiry/inquiryWriteForm.do">
          <div class="cs-card-icon">💬</div>
          <div class="cs-card-kicker">INQUIRY</div>
          <h2 class="cs-card-title">1:1 문의하기</h2>
          <p class="cs-card-desc">
            계정, 경기, 버그, 기타 문의를 작성하면 관리자가 확인 후 답변합니다.
          </p>
          <span class="cs-card-link">문의 작성하기 →</span>
        </a>
      </c:when>
      <c:otherwise>
        <a class="cs-card"
           href="${ctx}/users/loginUserForm.do"
           onclick="alert('로그인 후 1:1 문의를 작성할 수 있습니다.');">
          <div class="cs-card-icon">💬</div>
          <div class="cs-card-kicker">INQUIRY</div>
          <h2 class="cs-card-title">1:1 문의하기</h2>
          <p class="cs-card-desc">
            문의 작성은 로그인 후 이용할 수 있습니다.
          </p>
          <span class="cs-card-link">로그인 후 문의하기 →</span>
        </a>
      </c:otherwise>
    </c:choose>

    <c:choose>
      <c:when test="${not empty sessionScope.user_num}">
        <a class="cs-card" href="${ctx}/com/inquiry/inquiryList.do">
          <div class="cs-card-icon">📨</div>
          <div class="cs-card-kicker">MY INQUIRY</div>
          <h2 class="cs-card-title">내 문의내역</h2>
          <p class="cs-card-desc">
            내가 작성한 문의와 관리자 답변 상태를 확인할 수 있습니다.
          </p>
          <span class="cs-card-link">내 문의 확인하기 →</span>
        </a>
      </c:when>
      <c:otherwise>
        <a class="cs-card"
           href="${ctx}/users/loginUserForm.do"
           onclick="alert('로그인 후 내 문의내역을 확인할 수 있습니다.');">
          <div class="cs-card-icon">📨</div>
          <div class="cs-card-kicker">MY INQUIRY</div>
          <h2 class="cs-card-title">내 문의내역</h2>
          <p class="cs-card-desc">
            내가 작성한 문의 내역은 로그인 후 확인할 수 있습니다.
          </p>
          <span class="cs-card-link">로그인 후 확인하기 →</span>
        </a>
      </c:otherwise>
    </c:choose>

  </div>

  <div class="cs-guide">
    <div class="cs-guide-left">
      <div class="cs-guide-kicker">SUPPORT GUIDE</div>
      <h2 class="cs-guide-title">문의 전 확인해주세요</h2>
    </div>

    <div class="cs-guide-list">
      <div class="cs-guide-item">
        <strong>계정 관련</strong>
        <span>비밀번호 변경, 회원정보 수정은 마이페이지에서 먼저 확인해주세요.</span>
      </div>
      <div class="cs-guide-item">
        <strong>매치 관련</strong>
        <span>매치 신청, 취소, 경기 기록 관련 문의는 매치 번호와 팀명을 함께 적어주세요.</span>
      </div>
      <div class="cs-guide-item">
        <strong>신고 관련</strong>
        <span>부적절한 게시글, 댓글, 회원은 해당 화면의 신고 버튼을 통해 접수해주세요.</span>
      </div>
    </div>
  </div>

</section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>