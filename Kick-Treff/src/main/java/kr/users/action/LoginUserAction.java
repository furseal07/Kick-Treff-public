package kr.users.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.users.dao.UsersDAO;
import kr.users.vo.UsersVO;

public class LoginUserAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // ① 이미 로그인된 유저는 맨 먼저 돌려보내기
        HttpSession session = request.getSession();
        if (session.getAttribute("user_num") != null) {
            return "redirect:/main/main.do";
        }

        String id     = request.getParameter("login_id");
        String passwd = request.getParameter("passwd");

        // GET 요청(폼 접근)이면 파라미터가 없으므로 그냥 폼 리턴
        if (id == null || id.isBlank()) {
            return "users/login.jsp";
        }

        UsersDAO dao = UsersDAO.getInstance();
        UsersVO  vo  = dao.checkMember(id);

        // ② 아이디 없음
        if (vo == null) {
            request.setAttribute("errorMsg", "아이디 또는 비밀번호가 올바르지 않습니다.");
            return "users/login.jsp";
        }

        // ③ 비밀번호 불일치
     // ③ 비밀번호 불일치 (순수 비밀번호만 비교 불가능하므로 status 먼저 체크)
        int status = vo.getStatus();
        if (status == 2) {
            request.setAttribute("errorMsg", "이용이 정지된 계정입니다. 고객센터에 문의하세요.");
            return "users/login.jsp";
        }
        if (status == 3) {
            request.setAttribute("errorMsg", "탈퇴한 계정입니다.");
            return "users/login.jsp";
        }

        // ④ 그 다음 비밀번호 확인 (status == 1 인 상태에서만 도달)
        if (!vo.isCheckedPassword(passwd)) {
            request.setAttribute("errorMsg", "아이디 또는 비밀번호가 올바르지 않습니다.");
            return "users/login.jsp";
        }
        

        // ⑤ 로그인 성공
        dao.updateLastLogin(vo.getUser_num());

        session.setAttribute("user_num",    vo.getUser_num());
        session.setAttribute("user_id",     vo.getLogin_id());
        session.setAttribute("user_status", vo.getStatus());
        session.setAttribute("loginUser",   vo);
        
        int role = dao.getMyRole(vo.getUser_num());
        if(role == 3) {
        	return "redirect:/ref/dashboard.do";
        }
        
        if(role == 9) {
        	return "redirect:/adm/dashboard.do";
        }

        // 클럽 세션 정보
        ClubDAO clubDao = ClubDAO.getInstance();
        int userNum  = vo.getUser_num().intValue();
        int[] clubBrief = clubDao.getMyClubBrief(userNum);
        int myClubNum   = clubBrief[0];
        int clubRole    = clubBrief[1];

        if (myClubNum > 0) {
            session.setAttribute("myClubNum",    myClubNum);
            session.setAttribute("clubRole",     clubRole);
            session.setAttribute("isClubLeader", clubRole == 2);
        } else {
            session.removeAttribute("myClubNum");
            session.removeAttribute("clubRole");
            session.removeAttribute("isClubLeader");
        }

        // 로그인 전 접근하려던 페이지로 복귀
        String returnUrl = (String) session.getAttribute("returnUrl");
        if (returnUrl != null && !returnUrl.isBlank()) {
            session.removeAttribute("returnUrl");
            return "redirect:" + returnUrl;
        }

        return "redirect:/main/main.do";
    }
}