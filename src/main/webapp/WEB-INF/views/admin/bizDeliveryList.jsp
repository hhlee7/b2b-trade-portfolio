<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<%@ include file="/WEB-INF/common/head.jsp"%>
<title>배송 관리(기업)</title>
<!-- font -->
<link href="https://cdn.jsdelivr.net/gh/sunn-us/SUIT/fonts/static/woff2/SUIT.css" rel="stylesheet">
<!-- Bootstrap5 + DataTables CSS -->
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdn.datatables.net/1.13.8/css/dataTables.bootstrap5.min.css" rel="stylesheet">
	<style>
		body { font-family: Roboto, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Apple SD Gothic Neo", "Noto Sans KR", "Malgun Gothic", Arial, sans-serif; }
		a { text-decoration: none; color: inherit; }
		.board-tools { display:flex; gap:8px; align-items:center; justify-content:flex-end; margin-bottom:12px; }
		.board-total { color:#6c757d; font-size:.9rem; margin-right:auto; }
		.board-search { display:flex; gap:6px; }
		.board-table th, .board-table td { padding:14px 12px; border-bottom:1px solid #e9ecef; }
	</style>
</head>
<body>

<c:if test="${not empty msg}">
	<script>
		alert("${msg}");
	</script>
</c:if>

<!-- 공통 헤더 -->
<%@include file="/WEB-INF/common/header/header.jsp"%>

	<div class="container-xl py-3">
		<h1 class="h4 mb-3">배송 관리(기업 회원)</h1>

		<!-- 총 건수 / 문의 등록 페이지 / 검색 -->
		<div class="board-tools">
			<div class="board-total">총 ${page.totalCount}건</div>
			<div class="board-search">
				<input type="text" id="searchWord" value="${page.searchWord}" class="form-control form-control-sm" placeholder="계약 번호 검색">
				<button type="button" id="searchBtn" class="btn btn-dark btn-sm">
					<i class="bi bi-search"></i>
				</button>
			</div>
		</div>
	</div>
	
		<table id="table" class="table table-bordered table-hover datatable text-center nowrap">
			<thead class="table-light">
				<tr>
					<th>계약 번호</th>
					<th>계약금</th>
					<th>상태</th>
					<th>입금일시</th>
					<th>잔금</th>
					<th>상태</th>
					<th>입금일시</th>
					<th>배송지 주소</th>
					<th>배송 일시</th>
					<th>배송 상태</th>
					<th>배송 처리</th>
				</tr>
			</thead>
			<tbody>
				<c:forEach var="bizDeliveryList" items="${bizDeliveryList}">
					<tr>
						<td><a href="/admin/contractOne?contractNo=${bizDeliveryList.contractNo}">${bizDeliveryList.contractNo}</a></td>
						<td>₩<fmt:formatNumber value="${bizDeliveryList.downPayment}" pattern="#,###"/></td>
						<td>${bizDeliveryList.downPaymentStatus}</td>
						<td>${bizDeliveryList.downPaymentDate}</td>
						<td>₩<fmt:formatNumber value="${bizDeliveryList.finalPayment}" pattern="#,###"/></td>
						<td>${bizDeliveryList.finalPaymentStatus}</td>
						<td>${bizDeliveryList.finalPaymentDate}</td>
						<td>${bizDeliveryList.address}</td>
						<td>${bizDeliveryList.contractDeliveryTime}</td>
						<td>${bizDeliveryList.contractDeliveryStatus}</td>
						<td>
							<c:choose>
								<%-- 배송 처리 : null일 때만 가능 --%>
								<c:when test="${bizDeliveryList.contractDeliveryStatus eq null}">
									<form action="/admin/bizDeliveryUpdate" method="get">
										<input type="hidden" name="containerNo" value="${bizDeliveryList.containerNo}">
										<button type="submit" class="btn btn-dark btn-sm">배송</button>
									</form>
								</c:when>
								<%-- 배송 완료 처리 : 배송중일 때만 가능 --%>
								<c:when test="${bizDeliveryList.contractDeliveryStatus eq '배송중'}">
									<form action="/admin/bizDeliveryComplete" method="post" onsubmit="return confirm('배송 완료 처리하시겠습니까?');">
										<input type="hidden" name="contractDeliveryNo" value="${bizDeliveryList.contractDeliveryNo}">
										<button type="submit" class="btn btn-dark btn-sm">완료</button>
									</form>
								</c:when>
								<c:otherwise>
									<button type="button" class="btn btn-muted btn-sm" disabled>배송</button>
									<button type="button" class="btn btn-muted btn-sm" disabled>완료</button>
								</c:otherwise>
							</c:choose>
						</td>
					</tr>
				</c:forEach>
			</tbody>
		</table>

		<!-- 페이징 영역 -->
		<div class="category-pagination mt-4">
			<nav>
				<ul class="justify-content-center">
					<!-- 이전 버튼 -->
					<c:if test="${page.hasPrevBlock()}">
						<li>
							<a href="?currentPage=${page.startPage - 1}&searchWord=${page.searchWord}">
								<i class="bi bi-chevron-left"></i>
							</a>
						</li>
					</c:if>

					<!-- 페이지 번호 -->
					<c:forEach begin="${page.startPage}" end="${page.endPage}" var="i">
						<li>
							<a href="?currentPage=${i}&searchWord=${page.searchWord}" class="${i == page.currentPage ? 'active' : ''}">${i}</a>
						</li>
					</c:forEach>

					<!-- 다음 버튼 -->
					<c:if test="${page.hasNextBlock()}">
						<li>
							<a href="?currentPage=${page.endPage + 1}&searchWord=${page.searchWord}">
								<i class="bi bi-chevron-right"></i>
							</a>
						</li>
					</c:if>
				</ul>
			</nav>
		</div>


<!-- 공통 풋터 -->
<%@include file="/WEB-INF/common/footer/footer.jsp"%>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
	$(document).ready(function() {
		// 검색 기능
		function targetSearch() {
			const searchWord = $('#searchWord').val();
			const url = new URL(window.location.href);

			url.searchParams.set('searchWord', searchWord);
			url.searchParams.set('currentPage', 1);

			location.href = url.toString();
		}

		// 버튼 클릭 시 검색
		$('#searchBtn').click(targetSearch);

		// 엔터 키 입력 시 검색
		$('#searchWord').keypress(function(e) {
			if (e.which === 13) { // 13 = Enter 키 코드
				targetSearch();
			}
		});
	});
</script>

</body>
</html>