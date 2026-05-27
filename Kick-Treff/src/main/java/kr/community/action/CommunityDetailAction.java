package kr.community.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.community.dao.CommunityDAO;
import kr.community.vo.CommunityCommentVO;
import kr.community.vo.CommunityVO;
import kr.controller.Action;

public class CommunityDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
    	
    	response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
    	response.setHeader("Pragma", "no-cache");
    	response.setDateHeader("Expires", 0);

        long boardNum = parseLong(request.getParameter("board_num"));

        if (boardNum <= 0) {
            boardNum = parseLong(request.getParameter("boardNum"));
        }

        if (boardNum <= 0) {
            request.setAttribute("notice_msg", "잘못된 게시글 접근입니다.");
            request.setAttribute("notice_url", request.getContextPath() + "/com/community/list.do");
            return "common/alert_view.jsp";
        }

        CommunityDAO dao = CommunityDAO.getInstance();

        // 조회수 증가
        dao.updateReadCount(boardNum);

        // 게시글 상세 조회
        CommunityVO community = dao.getBoardDetail(boardNum);

        if (community == null) {
            request.setAttribute("notice_msg", "존재하지 않는 게시글입니다.");
            request.setAttribute("notice_url", request.getContextPath() + "/com/community/list.do");
            return "common/alert_view.jsp";
        }
        
        /* 이전글 / 다음글 */
        CommunityVO prevPost = dao.getPrevPost(boardNum);
        CommunityVO nextPost = dao.getNextPost(boardNum);

        // 댓글 목록 조회
        List<CommunityCommentVO> commentList = dao.getCommentList(boardNum);

        request.setAttribute("community", community);

        // detail.jsp가 post 이름도 같이 사용하고 있어서 둘 다 내려줌
        request.setAttribute("post", community);
        
        request.setAttribute("prevPost", prevPost);
        request.setAttribute("nextPost", nextPost);

        request.setAttribute("commentList", commentList);
        request.setAttribute("commentCount", commentList == null ? 0 : commentList.size());

        request.setAttribute("listUrl", request.getContextPath() + "/com/community/list.do");
        request.setAttribute("updateUrl", request.getContextPath() + "/com/community/updateForm.do");
        request.setAttribute("deleteUrl", request.getContextPath() + "/com/community/delete.do");
        request.setAttribute("commentWriteUrl", request.getContextPath() + "/com/community/comment/write.do");
        request.setAttribute("commentDeleteUrl", request.getContextPath() + "/com/community/comment/delete.do");

        return "community/detail.jsp";
    }

    private long parseLong(String value) {
        try {
            if (value == null || value.trim().length() == 0) {
                return 0;
            }

            return Long.parseLong(value.trim());
        } catch (Exception e) {
            return 0;
        }
    }
}