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
	<c:if test="${not hideFooter}">
	  <footer class="bs-footer">
	    <div class="bs-footer-inner">
	      <div>
	        <div class="bs-footer-brand">KICK<span class="lime">-</span>TREFF</div>
	        <div class="bs-footer-tagline">Football Matching Platform</div>
	      </div>
	
	      <div class="bs-footer-links">
	        <a class="bs-footer-link" href="${ctx}/com/about.do">서비스 소개</a>
	
	        <a class="bs-footer-link kt-policy-open" href="#" data-policy-open="terms" role="button">
	          이용약관
	        </a>
	
	        <a class="bs-footer-link kt-policy-open" href="#" data-policy-open="privacy" role="button">
	          개인정보처리방침
	        </a>
	
	        <a class="bs-footer-link" href="${ctx}/com/cs/main.do">고객센터</a>
	      </div>
	
	      <div class="bs-footer-copy">
	        © 2026 KICK-TREFF · ALL RIGHTS RESERVED · 쌍용 2차 프로젝트 4팀
	      </div>
	    </div>
	  </footer>
	</c:if>
	<%-- 이용약관 / 개인정보처리방침 모달 --%>
	<div class="kt-policy-modal" id="ktPolicyModal" aria-hidden="true">
	  <div class="kt-policy-backdrop" data-policy-close></div>
	
	  <section class="kt-policy-dialog" role="dialog" aria-modal="true" aria-labelledby="ktPolicyTitle" tabindex="-1">
	    <header class="kt-policy-head">
	      <div>
	        <p class="kt-policy-kicker">KICK-TREFF POLICY</p>
	        <h2 class="kt-policy-title" id="ktPolicyTitle">이용약관</h2>
	        <p class="kt-policy-date">시행일 2026.05.24</p>
	      </div>
	
	      <button type="button" class="kt-policy-close" data-policy-close aria-label="닫기">×</button>
	    </header>
	
	    <nav class="kt-policy-tabs" aria-label="정책 문서 선택">
	      <button type="button" class="kt-policy-tab is-active" data-policy-tab="terms">이용약관</button>
	      <button type="button" class="kt-policy-tab" data-policy-tab="privacy">개인정보처리방침</button>
	    </nav>
	
	    <div class="kt-policy-body">
	
	      <%-- 이용약관 --%>
	      <article class="kt-policy-panel is-active" data-policy-panel="terms">
	        <h3>제1조 목적</h3>
	        <p>
	          본 약관은 KICK-TREFF가 제공하는 아마추어 축구·풋살 팀 매칭 및 팀 통합 관리 서비스의 이용 조건,
	          절차, 회원과 서비스 운영자의 권리·의무 및 책임사항을 정함을 목적으로 합니다.
	        </p>
	
	        <h3>제2조 용어의 정의</h3>
	        <ol>
	          <li>“서비스”란 팀 생성, 팀원 관리, 매치 개설·신청, 경기 기록, 랭킹, 커뮤니티, 알림, 채팅, 포인트 기능 등 KICK-TREFF가 제공하는 웹 기반 기능을 말합니다.</li>
	          <li>“회원”이란 본 약관에 동의하고 회원가입을 완료하여 서비스를 이용하는 사용자를 말합니다.</li>
	          <li>“팀장”이란 클럽을 생성하거나 위임받아 팀 정보, 팀원, 매치 개설 등을 관리하는 회원을 말합니다.</li>
	          <li>“심판”이란 관리자가 부여한 권한으로 경기 결과와 선수 기록을 등록하는 특수 사용자를 말합니다.</li>
	          <li>“관리자”란 회원, 팀, 구장, 문의, 신고, 심판 계정 등 서비스 운영 전반을 관리하는 사용자를 말합니다.</li>
	        </ol>
	
	        <h3>제3조 약관의 효력 및 변경</h3>
	        <ol>
	          <li>본 약관은 서비스 화면에 게시하거나 기타 방법으로 공지함으로써 효력이 발생합니다.</li>
	          <li>서비스 운영자는 필요한 경우 관련 법령을 위반하지 않는 범위에서 약관을 변경할 수 있습니다.</li>
	          <li>변경된 약관은 적용일자 및 변경 사유를 명시하여 서비스 내 공지사항 또는 화면 안내를 통해 고지합니다.</li>
	        </ol>
	
	        <h3>제4조 회원가입 및 계정 관리</h3>
	        <ol>
	          <li>회원은 이름, 아이디, 비밀번호, 이메일, 닉네임, 전화번호, 주소, 포지션 등 서비스 이용에 필요한 정보를 입력하여 가입할 수 있습니다.</li>
	          <li>회원은 가입 시 정확한 정보를 제공해야 하며, 타인의 정보를 도용하거나 허위 정보를 입력해서는 안 됩니다.</li>
	          <li>회원은 본인의 계정과 비밀번호를 안전하게 관리해야 하며, 관리 소홀로 발생한 손해는 회원 본인에게 책임이 있습니다.</li>
	          <li>서비스 운영자는 부정 가입, 도용, 비정상 이용이 확인될 경우 계정 이용을 제한하거나 탈퇴 처리할 수 있습니다.</li>
	        </ol>
	
	        <h3>제5조 서비스의 제공</h3>
	        <ol>
	          <li>KICK-TREFF는 팀 생성 및 가입 신청, 팀원 관리, 매치 개설 및 신청, 경기 기록, 랭킹, 커뮤니티, 알림, 1:1 채팅, 고객센터 기능을 제공합니다.</li>
	          <li>일부 기능은 회원 권한에 따라 이용 범위가 달라질 수 있습니다.</li>
	          <li>서비스는 학습 프로젝트 및 시연 환경 기준으로 제공되며, 일부 기능은 실제 상용 서비스와 다르게 제한적으로 동작할 수 있습니다.</li>
	        </ol>
	
	        <h3>제6조 팀 및 매치 이용 규칙</h3>
	        <ol>
	          <li>회원은 하나의 팀에만 소속될 수 있으며, 팀 가입·탈퇴·팀장 권한은 서비스 정책에 따라 처리됩니다.</li>
	          <li>팀장 권한이 있는 회원은 매치를 개설하거나 타 팀의 매치에 신청할 수 있습니다.</li>
	          <li>회원은 매치 신청, 참여 여부 체크, 경기 리뷰, MOM 및 매너 투표를 성실하고 공정하게 이용해야 합니다.</li>
	          <li>노쇼, 허위 신청, 반복적인 비매너 행위가 확인될 경우 서비스 이용이 제한될 수 있습니다.</li>
	        </ol>
	
	        <h3>제7조 게시물 및 커뮤니티 이용</h3>
	        <ol>
	          <li>회원은 자유게시판, 팀 게시판, 댓글, 채팅 등에서 타인을 비방하거나 욕설, 광고, 음란물, 허위 정보, 개인정보 노출성 내용을 작성해서는 안 됩니다.</li>
	          <li>게시물의 저작권은 작성자에게 귀속되며, 서비스 운영자는 서비스 노출·운영·관리 목적 범위에서 게시물을 사용할 수 있습니다.</li>
	          <li>부적절한 게시물 또는 댓글은 신고 접수 또는 관리자 판단에 따라 숨김, 삭제, 이용 제한 등의 조치가 이루어질 수 있습니다.</li>
	        </ol>
	
	        <h3>제8조 포인트 및 아이템</h3>
	        <ol>
	          <li>서비스 내 포인트와 아이템은 프로젝트 시연을 위한 가상 기능이며 실제 현금 결제, 현금성 환급, 외부 거래 대상이 아닙니다.</li>
	          <li>포인트 충전, 사용, 환불 화면은 시뮬레이션 목적으로 제공되며 실제 결제 승인이나 금융 거래가 발생하지 않습니다.</li>
	          <li>회원이 부정한 방법으로 포인트 또는 아이템을 취득·사용한 경우 운영자는 해당 내역을 취소하거나 계정 이용을 제한할 수 있습니다.</li>
	        </ol>
	
	        <h3>제9조 서비스 이용 제한</h3>
	        <p>서비스 운영자는 다음 각 호에 해당하는 경우 회원의 서비스 이용을 제한할 수 있습니다.</p>
	        <ol>
	          <li>타인의 계정 또는 개인정보를 도용한 경우</li>
	          <li>서비스 운영을 방해하거나 시스템에 비정상적인 접근을 시도한 경우</li>
	          <li>욕설, 비방, 노쇼, 허위 정보 게시 등 다른 회원에게 피해를 주는 행위를 한 경우</li>
	          <li>관리자의 정당한 요청 또는 서비스 정책을 반복적으로 위반한 경우</li>
	        </ol>
	
	        <h3>제10조 회원 탈퇴</h3>
	        <ol>
	          <li>회원은 마이페이지에서 탈퇴를 신청할 수 있습니다.</li>
	          <li>탈퇴 시 계정은 비활성화되며, 경기 기록과 게시 이력 등 서비스 운영상 필요한 기록은 탈퇴회원 형태로 보존될 수 있습니다.</li>
	          <li>팀장 회원은 팀장 권한 양도 또는 팀 해체 후 탈퇴할 수 있습니다.</li>
	        </ol>
	
	        <h3>제11조 면책 및 책임 제한</h3>
	        <ol>
	          <li>서비스 운영자는 천재지변, 서버 장애, 네트워크 장애, 시연 환경 문제 등 불가항력으로 인한 서비스 중단에 대해 책임을 지지 않습니다.</li>
	          <li>회원 간 매치 약속, 경기 참여, 팀 운영 과정에서 발생한 분쟁은 당사자 간 해결을 원칙으로 하며, 운영자는 신고·문의 접수 범위 내에서 중재를 지원합니다.</li>
	          <li>본 서비스는 교육용 프로젝트로 제공되며 실제 사업자 서비스 수준의 법적·상업적 보장을 전제로 하지 않습니다.</li>
	        </ol>
	
	        <h3>제12조 준거법 및 분쟁 해결</h3>
	        <p>
	          본 약관과 서비스 이용에 관한 분쟁은 대한민국 법령을 기준으로 해결합니다.
	          서비스 이용 중 문의사항은 고객센터 또는 1:1 문의 기능을 통해 접수할 수 있습니다.
	        </p>
	      </article>
	
	      <%-- 개인정보처리방침 --%>
	      <article class="kt-policy-panel" data-policy-panel="privacy">
	        <h3>1. 개인정보 처리 목적</h3>
	        <p>
	          KICK-TREFF는 회원가입, 로그인, 본인 확인, 팀 및 매치 기능 제공, 경기 기록·랭킹 산정,
	          고객 문의 및 신고 처리, 알림 발송, 서비스 부정 이용 방지, 프로젝트 시연 및 운영 관리를 위해 개인정보를 처리합니다.
	        </p>
	
	        <h3>2. 처리하는 개인정보 항목</h3>
	        <ol>
	          <li>회원가입 및 계정 관리: 이름, 아이디, 비밀번호, 이메일, 전화번호, 닉네임, 성별, 생년월일, 주소, 포지션, 프로필 이미지</li>
	          <li>서비스 이용 과정: 소속 팀, 가입 신청 내역, 매치 신청 및 참석 여부, 경기 기록, 골·어시스트·카드 기록, MOM·매너 투표, 랭킹 점수, 게시글, 댓글, 문의, 신고, 알림, 채팅 메시지, 포인트 및 아이템 이용 내역</li>
	          <li>관리 및 보안 목적: 회원 권한, 계정 상태, 최근 로그인 일시, 제재 해제 예정일, 서비스 이용 기록</li>
	        </ol>
	
	        <h3>3. 개인정보의 보유 및 이용 기간</h3>
	        <ol>
	          <li>회원 정보는 회원 탈퇴 시까지 보유·이용합니다.</li>
	          <li>회원 탈퇴 시 이메일, 주소, 전화번호 등 개인 식별 정보는 삭제 또는 마스킹 처리하며, 닉네임은 탈퇴회원 형태로 익명화할 수 있습니다.</li>
	          <li>경기 기록, 팀 기록, 게시글·댓글, 신고·문의 등 서비스 운영 및 분쟁 대응에 필요한 기록은 삭제하지 않고 상태값 변경 또는 비식별 방식으로 보존될 수 있습니다.</li>
	          <li>법령에 따라 별도 보관이 필요한 경우 해당 법령에서 정한 기간 동안 보관합니다.</li>
	        </ol>
	
	        <h3>4. 개인정보의 제3자 제공</h3>
	        <p>
	          KICK-TREFF는 원칙적으로 회원의 개인정보를 외부 제3자에게 제공하지 않습니다.
	          다만 법령에 근거한 요청이 있거나 회원이 별도로 동의한 경우에는 필요한 범위에서 제공될 수 있습니다.
	        </p>
	
	        <h3>5. 개인정보 처리 위탁</h3>
	        <p>
	          현재 본 프로젝트는 로컬 시연 환경을 기준으로 운영되며 개인정보 처리 업무를 외부 업체에 위탁하지 않습니다.
	          향후 위탁이 발생하는 경우 수탁자, 위탁 업무, 보유 기간을 별도로 안내합니다.
	        </p>
	
	        <h3>6. 개인정보의 파기 절차 및 방법</h3>
	        <ol>
	          <li>보유 기간이 경과하거나 처리 목적이 달성된 개인정보는 지체 없이 삭제 또는 마스킹 처리합니다.</li>
	          <li>전자적 파일 형태의 개인정보는 복구가 어려운 방법으로 삭제하고, 데이터베이스 기록은 상태값 변경 또는 식별 정보 마스킹 방식으로 처리할 수 있습니다.</li>
	          <li>회원 탈퇴, 팀 해체, 경기 삭제 등은 서비스 기록 보존을 위해 실제 삭제가 아닌 Soft Delete 방식으로 처리될 수 있습니다.</li>
	        </ol>
	
	        <h3>7. 정보주체의 권리와 행사 방법</h3>
	        <ol>
	          <li>회원은 마이페이지에서 본인의 개인정보를 조회하거나 수정할 수 있습니다.</li>
	          <li>회원은 회원 탈퇴를 통해 개인정보 처리 정지를 요청할 수 있습니다.</li>
	          <li>개인정보 조회, 수정, 삭제, 처리 정지와 관련한 요청은 고객센터 또는 1:1 문의 기능을 통해 접수할 수 있습니다.</li>
	          <li>아이디, 이름, 가입일, 경기 기록 등 서비스 무결성 유지에 필요한 일부 항목은 직접 수정이 제한될 수 있습니다.</li>
	        </ol>
	
	        <h3>8. 자동 수집 장치의 설치·운영 및 거부</h3>
	        <p>
	          서비스는 로그인 상태 유지와 세션 관리를 위해 JSESSIONID와 같은 세션 쿠키를 사용할 수 있습니다.
	          해당 쿠키는 서비스 제공을 위한 필수 기능이며, 브라우저 설정을 통해 쿠키 저장을 거부할 수 있으나
	          이 경우 로그인이 필요한 기능 이용이 제한될 수 있습니다.
	        </p>
	
	        <h3>9. 개인정보의 안전성 확보 조치</h3>
	        <ol>
	          <li>비밀번호는 BCrypt 등 단방향 암호화 방식으로 저장합니다.</li>
	          <li>DB 접근 시 PreparedStatement 사용을 원칙으로 하여 SQL Injection 위험을 줄입니다.</li>
	          <li>권한별 접근 제어를 적용하여 일반 회원, 팀장, 심판, 관리자 기능을 구분합니다.</li>
	          <li>파일 업로드 시 허용 확장자와 용량을 제한하고 실행 파일 업로드를 차단합니다.</li>
	        </ol>
	
	        <h3>10. 개인정보 보호책임자 및 문의</h3>
	        <p>
	          개인정보 관련 문의는 KICK-TREFF 운영팀 또는 관리자 1:1 문의 기능을 통해 접수할 수 있습니다.
	          접수된 문의는 확인 후 서비스 운영 범위 내에서 답변합니다.
	        </p>
	
	        <h3>11. 개인정보처리방침의 변경</h3>
	        <p>
	          본 개인정보처리방침은 서비스 정책, 법령, 프로젝트 구현 범위 변경에 따라 수정될 수 있습니다.
	          변경 시 서비스 화면 또는 공지사항을 통해 안내합니다.
	        </p>
	      </article>
	    </div>
	
	    <footer class="kt-policy-foot">
	      <span>본 문서는 KICK-TREFF 프로젝트 시연용 정책 문서입니다.</span>
	      <button type="button" class="kt-policy-confirm" data-policy-close>확인</button>
	    </footer>
	  </section>
	</div>
</div><%-- /.kt-page --%>
<style>
.bs-footer-links .bs-footer-link.kt-policy-open {
  background: transparent;
  border: 0;
  box-shadow: none;
  cursor: pointer;
}

  /* 모달 전체 영역 */
  .kt-policy-modal {
    position: fixed;
    inset: 0;
    z-index: 9999;
    display: none;
    align-items: center;
    justify-content: center;
    padding: 24px;
  }

  .kt-policy-modal.is-open {
    display: flex;
  }

  /* 어두운 배경 */
  .kt-policy-backdrop {
    position: absolute;
    inset: 0;
    background: rgba(0, 0, 0, 0.72);
    backdrop-filter: blur(4px);
  }

  /* 모달 박스 */
  .kt-policy-dialog {
    position: relative;
    width: min(760px, calc(100vw - 32px));
    max-height: min(760px, calc(100vh - 48px));
    display: flex;
    flex-direction: column;

    background: var(--bs-surface, #111);
    color: var(--bs-white, #fff);
    border: 1px solid var(--bs-border-hi, #484848);
    border-radius: 18px;
    box-shadow: 0 24px 80px rgba(0, 0, 0, 0.55);
    overflow: hidden;
    outline: none;
  }

  .kt-policy-head {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    gap: 20px;
    padding: 24px 26px 18px;
    border-bottom: 1px solid var(--bs-border, #2e2e2e);
    background:
      radial-gradient(circle at 10% 0%, rgba(201, 255, 0, 0.13), transparent 34%),
      var(--bs-black-90, #111);
  }

  .kt-policy-kicker {
    margin: 0 0 8px;
    font-family: var(--bs-font-mono, monospace);
    font-size: 10px;
    letter-spacing: 2px;
    color: var(--bs-lime, #C9FF00);
  }

  .kt-policy-title {
    margin: 0;
    font-family: var(--bs-font-heading, sans-serif);
    font-size: 30px;
    font-weight: 800;
    letter-spacing: 0.5px;
    line-height: 1.05;
  }

  .kt-policy-date {
    margin: 8px 0 0;
    font-size: 12px;
    color: var(--bs-gray-60, #aaa);
  }

  .kt-policy-close {
    width: 38px;
    height: 38px;
    border: 1px solid var(--bs-border-hi, #484848);
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.06);
    color: var(--bs-white, #fff);
    font-size: 26px;
    line-height: 1;
    cursor: pointer;
    transition: background 0.16s ease, transform 0.16s ease;
  }

  .kt-policy-close:hover {
    background: rgba(201, 255, 0, 0.14);
    transform: rotate(90deg);
  }

  .kt-policy-tabs {
    display: flex;
    gap: 8px;
    padding: 12px 18px;
    border-bottom: 1px solid var(--bs-border, #2e2e2e);
    background: var(--bs-black, #000);
  }

  .kt-policy-tab {
    flex: 1;
    min-height: 38px;
    border: 1px solid var(--bs-border, #2e2e2e);
    border-radius: 999px;
    background: var(--bs-surface-2, #1a1a1a);
    color: var(--bs-gray-60, #aaa);
    font-size: 13px;
    font-weight: 700;
    cursor: pointer;
    transition: color 0.16s ease, border-color 0.16s ease, background 0.16s ease;
  }

  .kt-policy-tab.is-active {
    background: var(--bs-lime, #C9FF00);
    border-color: var(--bs-lime, #C9FF00);
    color: var(--bs-black, #000);
  }

  .kt-policy-body {
    overflow-y: auto;
    padding: 24px 28px 8px;
  }

  .kt-policy-panel {
    display: none;
  }

  .kt-policy-panel.is-active {
    display: block;
  }

  .kt-policy-panel h3 {
    margin: 24px 0 10px;
    font-family: var(--bs-font-heading, sans-serif);
    font-size: 20px;
    font-weight: 700;
    color: var(--bs-lime, #C9FF00);
  }

  .kt-policy-panel h3:first-child {
    margin-top: 0;
  }

  .kt-policy-panel p,
  .kt-policy-panel li {
    font-size: 14px;
    line-height: 1.8;
    color: var(--bs-gray-20, #D8D8D8);
  }

  .kt-policy-panel ol {
    margin: 0;
    padding-left: 20px;
  }

  .kt-policy-panel li + li {
    margin-top: 6px;
  }

  .kt-policy-foot {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 16px;
    padding: 16px 22px;
    border-top: 1px solid var(--bs-border, #2e2e2e);
    background: var(--bs-black-90, #111);
    color: var(--bs-gray-60, #aaa);
    font-size: 12px;
  }

  .kt-policy-confirm {
    min-width: 84px;
    height: 36px;
    border: 0;
    border-radius: 999px;
    background: var(--bs-lime, #C9FF00);
    color: var(--bs-black, #000);
    font-weight: 800;
    cursor: pointer;
  }

  @media (max-width: 640px) {
    .kt-policy-modal {
      padding: 12px;
    }

    .kt-policy-dialog {
      width: 100%;
      max-height: calc(100vh - 24px);
      border-radius: 14px;
    }

    .kt-policy-head {
      padding: 20px 18px 16px;
    }

    .kt-policy-title {
      font-size: 26px;
    }

    .kt-policy-tabs {
      padding: 10px 12px;
    }

    .kt-policy-body {
      padding: 20px 18px 8px;
    }

    .kt-policy-foot {
      flex-direction: column;
      align-items: stretch;
    }

    .kt-policy-confirm {
      width: 100%;
    }
  }
</style>
<%-- 페이지 전용 JS --%>
<c:if test="${not empty pageJs}">
  <script src="${ctx}/js/${pageJs}"></script>
</c:if>

<script>
(function () {
  var modal = document.getElementById('ktPolicyModal');
  if (!modal) return;

  var title = document.getElementById('ktPolicyTitle');
  var dialog = modal.querySelector('.kt-policy-dialog');
  var openButtons = document.querySelectorAll('[data-policy-open]');
  var closeButtons = modal.querySelectorAll('[data-policy-close]');
  var tabs = modal.querySelectorAll('[data-policy-tab]');
  var panels = modal.querySelectorAll('[data-policy-panel]');
  var lastFocused = null;

  function setPolicy(type) {
    var isPrivacy = type === 'privacy';

    title.textContent = isPrivacy ? '개인정보처리방침' : '이용약관';

    tabs.forEach(function (tab) {
      var tabType = tab.getAttribute('data-policy-tab');
      tab.classList.toggle('is-active', tabType === type);
    });

    panels.forEach(function (panel) {
      var panelType = panel.getAttribute('data-policy-panel');
      panel.classList.toggle('is-active', panelType === type);
    });
  }

  function openModal(type) {
    lastFocused = document.activeElement;

    setPolicy(type || 'terms');

    modal.classList.add('is-open');
    modal.setAttribute('aria-hidden', 'false');

    document.body.style.overflow = 'hidden';

    setTimeout(function () {
      dialog.focus();
    }, 0);
  }

  function closeModal() {
    modal.classList.remove('is-open');
    modal.setAttribute('aria-hidden', 'true');

    document.body.style.overflow = '';

    if (lastFocused && typeof lastFocused.focus === 'function') {
      lastFocused.focus();
    }
  }

  openButtons.forEach(function (button) {
	  button.addEventListener('click', function (event) {
	    event.preventDefault();

	    var type = button.getAttribute('data-policy-open');
	    openModal(type);
	  });
	});

  closeButtons.forEach(function (button) {
    button.addEventListener('click', closeModal);
  });

  tabs.forEach(function (tab) {
    tab.addEventListener('click', function () {
      var type = tab.getAttribute('data-policy-tab');
      setPolicy(type);
    });
  });

  document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape' && modal.classList.contains('is-open')) {
      closeModal();
    }
  });
})();
</script>
<%-- ★ 알림 드롭다운 JS --%>
<script src="${ctx}/js/notification-dropdown.js?v=2"></script>


</body>
</html>
