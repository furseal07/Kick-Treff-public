package kr.users.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.users.dao.MyPageDAO;
import kr.users.dao.UserWithdrawalDAO;
import kr.users.vo.MyPageVO;
import kr.users.vo.UserWithdrawalInfoVO;
import kr.util.AuthUtil;

public class MyPageAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // 1. 로그인 체크
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        // 2. 로그인 사용자 번호 가져오기
        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        // 3. 마이페이지 정보 조회
        MyPageDAO dao = MyPageDAO.getInstance();
        MyPageVO mypage = dao.getMyPage(userNum);

        // 4. DB에 사용자 정보가 없거나 비정상 상태인 경우 방어
        if (mypage == null) {
            request.setAttribute("alertMsg", "회원 정보를 찾을 수 없습니다. 다시 로그인해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/users/loginUserForm.do");
            return "common/alert.jsp";
        }

        // 5. 사용자 사이드바용 소속 클럽 번호 세션 저장
        HttpSession session = request.getSession(false);

        if (session != null) {
            if (mypage.getClubNum() != null && mypage.getClubNum() > 0) {
                session.setAttribute("myClubNum", mypage.getClubNum());
            } else {
                session.removeAttribute("myClubNum");
            }
        }

        // 6. JSP 전달
     // 회원 탈퇴 모달용 상태 정보 조회
        UserWithdrawalInfoVO withdrawalInfo =
                UserWithdrawalDAO.getInstance().getWithdrawalInfo(userNum);

        // JSP 전달
        request.setAttribute("mypage", mypage);
        request.setAttribute("withdrawalInfo", withdrawalInfo);

        return "users/myPage.jsp";
    }
} 