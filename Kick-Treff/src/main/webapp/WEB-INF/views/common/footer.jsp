<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
═══════════════════════════════════════════════════════════════════
  KICK-TREFF · _layout-footer.jsp
  모든 페이지 하단 공통 (main 닫기 + footer + 닫는 태그)
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
  </main><%-- /.kt-main --%>

  <%-- ══════════════════ 푸터 ══════════════════ --%>
  <footer class="bs-footer">
    <div class="bs-footer-inner">
      <div>
        <div class="bs-footer-brand">KICK<span class="lime">-</span>TREFF</div>
        <div class="bs-footer-tagline">Football Matching Platform</div>
      </div>

      <div class="bs-footer-links">
        <a class="bs-footer-link" href="${ctx}/about">서비스 소개</a>
        <a class="bs-footer-link" href="${ctx}/terms">이용약관</a>
        <a class="bs-footer-link" href="${ctx}/privacy">개인정보처리방침</a>
        <a class="bs-footer-link" href="${ctx}/cs">고객센터</a>
      </div>

      <div class="bs-footer-copy">
        © 2026 KICK-TREFF · ALL RIGHTS RESERVED · 쌍용 2차 프로젝트 4팀
      </div>
    </div>
  </footer>

</div><%-- /.kt-page --%>

<%-- 페이지별 JS (각 JSP에서 pageJs 변수에 경로 지정) --%>
<c:if test="${not empty pageJs}">
  <script src="${ctx}/js/${pageJs}"></script>
</c:if>

</body>
</html>
