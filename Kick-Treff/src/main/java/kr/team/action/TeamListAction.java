package kr.team.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;

/**
 * 팀 찾기 목록 Action
 * URL: /com/team/list.do (GET)
 *
 * ▶ request attributes 설정:
 *   - teamList           : List<ClubVO>  팀 목록
 *   - totalCount         : int           전체 팀 수
 *   - currentPage        : int           현재 페이지
 *   - totalPages         : int           전체 페이지 수
 *   - startPage          : int           페이징 시작 번호
 *   - endPage            : int           페이징 끝 번호
 *   - filterQuery        : String        페이징에 쓸 필터 쿼리스트링
 *   - myClub             : ClubVO        내 소속팀 (없으면 null)
 *   - myClubStat         : Map           내 팀 전적
 *   - myClubMemberCount  : int           내 팀 인원 수
 *   - recruitingCount    : int           모집중 팀 수
 *   - closedCount        : int           모집마감 팀 수
 */

public class TeamListAction implements Action{

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		return "team/teamList.jsp";
	}

}
