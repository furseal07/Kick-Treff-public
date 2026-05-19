<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
═══════════════════════════════════════════════════════════════════
  KICK-TREFF · footer.jsp (v2)
  - 사이드바 있음(useSidebar): shell-main 닫기 + shell 닫기
  - 사이드바 없음:              main 닫기
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

  <c:choose>
    <c:when test="${not empty useSidebar}">
      </main><%-- /.kt-shell-main --%>
      </div><%-- /.kt-shell --%>
    </c:when>
    <c:otherwise>
      </main><%-- /.kt-main --%>
    </c:otherwise>
  </c:choose>

  <%-- 푸터 --%>
  <footer class="bs-footer">
    <div class="bs-footer-inner">
      <div>
        <div class="bs-footer-brand">KICK<span class="lime">-</span>TREFF</div>
        <div class="bs-footer-tagline">Football Matching Platform</div>
      </div>
      <div class="bs-footer-links">
        <a class="bs-footer-link" href="${ctx}/about.do">서비스 소개</a>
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

<%-- 페이지 전용 JS --%>
<c:if test="${not empty pageJs}">
  <script src="${ctx}/js/${pageJs}"></script>
</c:if>

<%-- ★ 알림 드롭다운 JS --%>
<script src="${ctx}/js/notification-dropdown.js?v=2"></script>

</body>
</html>
