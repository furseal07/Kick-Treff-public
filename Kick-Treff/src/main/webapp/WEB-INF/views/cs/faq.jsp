<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="pageTitle" value="자주 묻는 질문" />
<c:set var="activeNav" value="cs" />
<c:set var="pageCss" value="cs-main.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<section class="cs-page">

  <div class="cs-hero cs-hero-small">
	<div class="cs-eyebrow">KICK-TREFF SUPPORT</div>
		<h1 class="cs-title cs-title-ko">자주 묻는 질문</h1>
		<p class="cs-desc">
		  KICK-TREFF 이용 중 자주 묻는 질문을 정리했습니다.
		  원하는 답변을 찾지 못했다면 1:1 문의를 남겨주세요.
		</p>

    <div class="cs-hero-actions">
      <a class="cs-primary-btn" href="${ctx}/com/cs/main.do">고객센터 홈</a>

      <c:choose>
        <c:when test="${not empty sessionScope.user_num}">
          <a class="cs-outline-btn" href="${ctx}/com/inquiry/inquiryWriteForm.do">1:1 문의하기</a>
        </c:when>
        <c:otherwise>
          <a class="cs-outline-btn"
             href="${ctx}/users/loginUserForm.do"
             onclick="alert('로그인 후 1:1 문의를 작성할 수 있습니다.');">
            1:1 문의하기
          </a>
        </c:otherwise>
      </c:choose>
    </div>
  </div>

	<div class="cs-faq-wrap" id="csFaqAccordion">
	  <c:forEach var="faq" items="${faqList}" varStatus="st">
	    <div class="cs-faq-item ${st.first ? 'is-open' : ''}">
	      <button type="button"
	              class="cs-faq-question"
	              id="faq-question-${st.index}"
	              aria-expanded="${st.first ? 'true' : 'false'}"
	              aria-controls="faq-panel-${st.index}">
	        <span class="cs-faq-q-mark">Q</span>
	        <span class="cs-faq-q-text">
	          <c:out value="${faq.question}" />
	        </span>
	      </button>
	
	      <div class="cs-faq-panel"
	           id="faq-panel-${st.index}"
	           role="region"
	           aria-labelledby="faq-question-${st.index}"
	           aria-hidden="${st.first ? 'false' : 'true'}">
	        <div class="cs-faq-answer">
	        <br>
	          <c:out value="${faq.answer}" />
	        </div>
	      </div>
	    </div>
	  </c:forEach>
	</div>

</section>
<script>
document.addEventListener('DOMContentLoaded', function () {
  var accordion = document.getElementById('csFaqAccordion');

  if (!accordion) {
    return;
  }

  var items = Array.prototype.slice.call(
    accordion.querySelectorAll('.cs-faq-item')
  );

  function getButton(item) {
    return item.querySelector('.cs-faq-question');
  }

  function getPanel(item) {
    return item.querySelector('.cs-faq-panel');
  }

  function openItem(item) {
    var button = getButton(item);
    var panel = getPanel(item);

    item.classList.add('is-open');
    button.setAttribute('aria-expanded', 'true');
    panel.setAttribute('aria-hidden', 'false');

    panel.style.maxHeight = panel.scrollHeight + 'px';
  }

  function closeItem(item) {
    var button = getButton(item);
    var panel = getPanel(item);

    item.classList.remove('is-open');
    button.setAttribute('aria-expanded', 'false');
    panel.setAttribute('aria-hidden', 'true');

    /*
      현재 높이를 한 번 지정한 뒤 0으로 줄여야
      닫힐 때도 부드럽게 애니메이션이 적용됨
    */
    panel.style.maxHeight = panel.scrollHeight + 'px';

    requestAnimationFrame(function () {
      panel.style.maxHeight = '0px';
    });
  }

  function closeOtherItems(activeItem) {
    items.forEach(function (item) {
      if (item !== activeItem && item.classList.contains('is-open')) {
        closeItem(item);
      }
    });
  }

  function syncOpenedPanelHeight() {
    items.forEach(function (item) {
      var panel = getPanel(item);

      if (item.classList.contains('is-open')) {
        panel.style.maxHeight = panel.scrollHeight + 'px';
      } else {
        panel.style.maxHeight = '0px';
      }
    });
  }

  items.forEach(function (item) {
    var button = getButton(item);

    button.addEventListener('click', function () {
      var isOpen = item.classList.contains('is-open');

      if (isOpen) {
        closeItem(item);
        return;
      }

      closeOtherItems(item);
      openItem(item);
    });
  });

  syncOpenedPanelHeight();

  window.addEventListener('load', syncOpenedPanelHeight);

  var resizeTimer = null;

  window.addEventListener('resize', function () {
    clearTimeout(resizeTimer);

    resizeTimer = setTimeout(function () {
      syncOpenedPanelHeight();
    }, 120);
  });
});
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>