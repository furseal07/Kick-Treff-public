package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchDetailVO;
import kr.match.vo.MatchPlayerRecordVO;
import kr.users.dao.UsersDAO;

public class MatchRecordUpdateFormAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
        Long user_num = (Long) session.getAttribute("user_num");

        if (user_num == null) {
            return "redirect:" + request.getContextPath() + "/users/loginForm.do";
        }

        UsersDAO userDAO = UsersDAO.getInstance();
        int myRole = userDAO.getMyRole(user_num);

        if (myRole != 3) {
            request.setAttribute("notice_msg", "접근 권한이 없습니다.");
            request.setAttribute("notice_url", request.getContextPath() + "/match/list.do");
            return "common/alert_view.jsp";
        }

        long match_num = Long.parseLong(request.getParameter("match_num"));

        MatchDAO matchDAO = MatchDAO.getInstance();

        if (!matchDAO.hasMatchResult(match_num)) {
            request.setAttribute("notice_msg", "아직 등록된 경기 결과가 없습니다. 먼저 경기 결과를 작성해주세요.");
            request.setAttribute("notice_url", request.getContextPath() + "/ref/recordForm.do?match_num=" + match_num);
            return "common/alert_view.jsp";
        }

        MatchDetailVO detail = matchDAO.getMatchDetail(match_num);
        List<MatchPlayerRecordVO> playerList = matchDAO.getPlayerRecordList(match_num);

        request.setAttribute("detail", detail);
        request.setAttribute("playerList", playerList);
        request.setAttribute("activeSide", "ref-matches");

        return "ref/matchRecordUpdateForm.jsp";
	}

}
