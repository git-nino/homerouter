<!-- Copyright 2011, Fiberhome Telecommunication Technologies Co.,Ltd. All Rights Reserved. -->
<html>
<head>
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="-1">
<meta http-equiv="Refresh" content="20">
<meta charset="utf-8">
<link rel="stylesheet" href="../style/style.css" type="text/css"/>
<script type="text/javascript" src="/lang/b28n.js"></script>
<script type="text/javascript" src="/js/utils.js"></script>
<script type="text/javascript" src="../js/jquery.js"></script>
<script type="text/javascript" src="/js/checkValue.js"></script>
<title>DHCP Clients List</title>
<script language="JavaScript" type="text/javascript">

/*   asp page add whether user login check begin */
var  checkResult = '2'
web_access_check( checkResult) ;
/* add whether user login check end */

var lang = '';
Butterlate.setTextDomain("internet", lang);
var size = '12';
var ispNameCode = '34';

function initTranslation()
{
	var e = document.getElementById("dhcp_userListPrompt");
	if(ispNameCode == 50)//PLE_PALTEL
	{
		e.innerHTML = _("userListPrompt");
	}
	else
	{
		e.innerHTML = _("dhcp_userListPrompt");
	}
	
	e = document.getElementById("dhcp_userListHead");
	if(ispNameCode == 50)//PLE_PALTEL
	{
		e.innerHTML = _("userListHead");
	}
	else
	{
		e.innerHTML = _("dhcp_userListHead");
	}
	
	e = document.getElementById("dhcp_hostnameTitle");
	e.innerHTML = _("dhcp_hostnameTitle");
	e = document.getElementById("dhcp_macTitle");
	e.innerHTML = _("dhcp_macTitle");
	e = document.getElementById("dhcp_ipTitle");
	e.innerHTML = _("dhcp_ipTitle");
	e = document.getElementById("dhcp_hiredTimeTitle");
	e.innerHTML = _("dhcp_hiredTimeTitle");
	e = document.getElementById("dhcp_typeTitle");
	e.innerHTML = _("dhcp_typeTitle");
	e = document.getElementById("dhcp_StatusTitle");
	e.innerHTML = _("dhcp_StatusTitle");
}

function initValue()
{	
	initTranslation();
	if(ispNameCode != 12)
	{
		setDisplay("dhcp_StatusTitle", "none");
	}

	if(ispNameCode == 42)//PAK_CYBERNET
	{
		setDisplay("connection_type_title", "");
	}
	
	var listInfo = $("#div_list").html();
	$("#div_list").html(changeipAddress(listInfo));	
}

</script>
</head>
<body class="mainbody" onLoad="initValue()">
<table border="0" cellpadding="0" cellspacing="0" width="100%">
  <tbody>
    <tr>
      <td class="prompt"><table border="0" cellpadding="0" cellspacing="0" width="100%">
          <tbody>
            <tr>
              <td id="dhcp_userListPrompt" class="title_01" style="padding-left: 10px;" width="100%"></td>
            </tr>
          </tbody>
        </table></td>
    </tr>
    <tr>
      <td height="5px"></td>
    </tr>
  </tbody>
</table>
<div id='div_list'>
  <table class="tabal_bg" border="0" cellpadding="0" cellspacing="1" width="100%">
    <tbody>
      <tr class="tabal_head">
        <td colspan="5" id="dhcp_userListHead">DHCP Clients List</td>
      </tr>
      <tr class="tabal_title">
        <td width="5%">ID</td>
        <td width="21%"id="dhcp_hostnameTitle">Hostname</td>
        <td width="8%"id="connection_type_title" style="display: none">Connection Type</td>
        <td width="18%"id="dhcp_macTitle">MAC</td>
        <td width="18%"id="dhcp_ipTitle">IP</td>
        <td width="15%"id="dhcp_hiredTimeTitle">Hired Time</td>
        <td width="15%"id="dhcp_typeTitle">Type</td>
        <td width="8%" id="dhcp_StatusTitle">Status</td>
      </tr>
      <TR class='tabal_01'>
<TD align='center'>1</TD><TD align='center'>test-laptop</TD><TD align='center'>02:00:00:00:00:11</TD><TD align='center'>192axs@o168axs@o1axs@o11</TD><TD align='center'>202329</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>2</TD><TD align='center'>test-phone</TD><TD align='center'>02:00:00:00:00:12</TD><TD align='center'>192axs@o168axs@o1axs@o3</TD><TD align='center'>245725</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>3</TD><TD align='center'>test-client-3</TD><TD align='center'>02:00:00:00:00:24</TD><TD align='center'>192axs@o168axs@o1axs@o4</TD><TD align='center'>256206</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>4</TD><TD align='center'>test-client-4</TD><TD align='center'>02:00:00:00:00:26</TD><TD align='center'>192axs@o168axs@o1axs@o5</TD><TD align='center'>223751</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>5</TD><TD align='center'>test-client-5</TD><TD align='center'>02:00:00:00:00:23</TD><TD align='center'>192axs@o168axs@o1axs@o6</TD><TD align='center'>257277</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>6</TD><TD align='center'>test-client-6</TD><TD align='center'>02:00:00:00:00:25</TD><TD align='center'>192axs@o168axs@o1axs@o7</TD><TD align='center'>247668</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>7</TD><TD align='center'>test-client-7</TD><TD align='center'>02:00:00:00:00:31</TD><TD align='center'>192axs@o168axs@o1axs@o12</TD><TD align='center'>114751</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>8</TD><TD align='center'>test-client-8</TD><TD align='center'>02:00:00:00:00:22</TD><TD align='center'>192axs@o168axs@o1axs@o9</TD><TD align='center'>257618</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>9</TD><TD align='center'></TD><TD align='center'>02:00:00:00:00:32</TD><TD align='center'>192axs@o168axs@o1axs@o10</TD><TD align='center'>222854</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>10</TD><TD align='center'>test-client-10</TD><TD align='center'>02:00:00:00:00:33</TD><TD align='center'>192axs@o168axs@o1axs@o13</TD><TD align='center'>201163</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>11</TD><TD align='center'>test-client-11</TD><TD align='center'>02:00:00:00:00:34</TD><TD align='center'>192axs@o168axs@o1axs@o2</TD><TD align='center'>191066</TD><TD  align='center'>Dynamic</TD></TR>
<TR class='tabal_01'>
<TD align='center'>12</TD><TD align='center'>test-client-12</TD><TD align='center'>02:00:00:00:00:21</TD><TD align='center'>192axs@o168axs@o1axs@o15</TD><TD align='center'>258836</TD><TD  align='center'>Dynamic</TD></TR>

    </tbody>
  </table>
</div>
<br>
<strong style="color:#FF0033"><span id="dhcp_getRstPrompt"></span></strong>
</td>
</tr>
</table>
</body>
</html>
