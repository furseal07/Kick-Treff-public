package kr.community.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.community.dao.CommunityDAO;
import kr.community.vo.CommunityVO;
import kr.controller.Action;

public class CommunityDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        Long board_num = Long.parseLong(request.getParameter("board_num"));

        CommunityDAO dao = CommunityDAO.getInstance();

        // 조회수 증가
        dao.updateReadCount(board_num);

        // 게시글 상세 조회
        CommunityVO community = dao.getBoardDetail(board_num);

        if (community == null) {
            request.setAttribute("notice_msg", "존재하지 않는 게시글입니다.");
            request.setAttribute("notice_url", request.getContextPath() + "/com/community/list.do");
            return "common/alert_view.jsp";
        }

        request.setAttribute("community", community);

        return "community/detail.jsp";
    }
}