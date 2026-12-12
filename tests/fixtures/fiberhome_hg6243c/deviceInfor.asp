<html>
<head>
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="-1">
<meta charset="utf-8">
<meta http-equiv="Refresh" content="20">
<link rel="stylesheet" href="../style/style.css" type="text/css"/>
<script type="text/javascript" src="/lang/b28n.js"></script>
<script type="text/javascript" src="/js/utils.js"></script>
<script type="text/javascript" src="/js/checkValue.js"></script>
<script type="text/javascript" src="/js/jquery.js"></script>
<title>Device Information</title>
<script language="JavaScript" type="text/javascript">

var checkResult = '2'
web_access_check(checkResult);
var token = <REDACTED>"

var lang = '';
Butterlate.setTextDomain("state", lang);

var setDeviceInfoSync = '0';
var sncfgSync = '0';

var catvFlag = '0'; 
var ispMinorNameCode = '';
var ispNameCode = '34';
var reg_state = '0';
var ONT_state = 'O5(STATE_OPERATION)';
var defaultpassword = '';
var curUserType = '1';

function initTranslation()
{
	var e = document.getElementById("deviceinf_prompt");
	e.innerHTML = _("deviceinf_prompt");

	e = document.getElementById("DeInf");
	e.innerHTML = _("DeInf");
	e = document.getElementById("softver");
	e.innerHTML = _("softver");
	e = document.getElementById("hardver");
	e.innerHTML = _("hardver");
	e = document.getElementById("device_model");
	e.innerHTML = _("device_model");
	e = document.getElementById("device_descrip");
	e.innerHTML = _("device_descrip");
	e = document.getElementById("ONU_state");
	e.innerHTML = _("ONU_state");
	e = document.getElementById("ONU_reg_title");
	e.innerHTML = _("ONU_reg_title");
	e = document.getElementById("pon_reg_title");
	e.innerHTML = _("pon_reg_title");
	e = document.getElementById("CPU_rate");
	e.innerHTML = _("CPU_rate");
	e = document.getElementById("mem_rate");
	e.innerHTML = _("mem_rate");
	e = document.getElementById("flash_rate");
	e.innerHTML = _("flash_rate");
	e = document.getElementById("server_port");
	e.innerHTML = _("server_port");
	e = document.getElementById("rf_power_title");
	e.innerHTML = _("rf_power_title");
	e = document.getElementById("catv_revpower_title");
	e.innerHTML = _("catv_revpower_title");
	e = document.getElementById("catv_enable_title");
	e.innerHTML = _("catv_enable_title");
	
			
}

function codeTransform1()  /*Guangdong Unicom displays pon registration certification status*/
{
	var codeTxt;
	reg_state = parseInt(reg_state);

	/* modify by wuxiaojuan, 20150922, Reason:On gaochao's request, the O5 is judged when the return value is 0/99. */
	if(reg_state == 0 || reg_state == 99)
	{
		/* modify by wuxiaojuan, 20150424, Reason:When the physical password authentication succeeds, reg_state is also 99, and it is necessary to judge the O5 state. */
		if(ONT_state == "O5(STATE_OPERATION)")
		{
			codeTxt = "Registered and certified";
		}
		else
		{
			codeTxt = "Unregistered and not certified";
		}
	}
	else		//-1
	{
		codeTxt = "Registered and uncertified";
	}

	return codeTxt;
}

function initValue()
{
	/* modify by chenpeng, 20181225, Reason: Thailand TRUE removes the account for the first time to log in to force the password change. After successful login, 
	    jump directly to the deviceInfor.asp page.Source of demand:qiankai */
	/* modify by wuxj, 20170904, Reason: The first time you log in to the maintenance account, you still need to change the password..Source of demand:qiankai */
	//if(ispNameCode == 8 || ispNameCode == 22) /* pldt/Thailand TRUE */
	if(ispNameCode == 8) /* pldt*/
	{
		if(defaultpassword = <REDACTED> 1) /*Log in with the default password*/
		{
			top.location = "../management/account_self_admin_pldt.asp";
		}
	}

	initTranslation();
	
	/*add begin by yclv, 20160927, The Romanian/MAGYAR_4IG version of the normal user logs in with the default account password and jumps to the account management page.*/
	if((ispNameCode == 9 || ispNameCode == 54) && (curUserType == 1))
	{
		if(defaultpassword = <REDACTED> 1) /*Log in with the default password*/
		{
			alert("Please modify the default password!");
			this.location = "../management/account_self_admin.asp";
		}
	}
	
	/*add by zhangbin,20220613, when UMNIAH normal user login in the first time, it is suggested to change the password*/
	//if((ispNameCode == 41) && (curUserType == 1))
	//{
		//if(first_login_flag == "true")
		//{
			/*(if(window.confirm(_("changePWDalert")))
			{
				this.location.href="../management/account_self_admin_pldt.asp";
			}*/
			
			//alert(_("changePWDalert"));
			//this.location = "../management/account_self_admin.asp";
			
			/*add by zhangbin,20220705,only prompt once*/
			//$.ajax({
				//type: "get",
				//url: '/goform/set_first_login_flag',
			//});
			
		//}
		
	//}
	
	if(catvFlag == 1)
	{
		setDisplay("catv_rf", "");
	}
	else
	{
		setDisplay("catv_rf", "none");
	}

	if(ispMinorNameCode == 305) /*Guangdong Unicom displays pon registration certification status*/
	{
		setDisplay("pon_state_tr", "");
	}

	if(ispNameCode == 9 || ispNameCode == 54) /*Romanian/MAGYAR_4IG version*/
	{
		if(curUserType == 1)
		{
			setDisplay("hardver_tr", "none");
			setDisplay("device_descrip_tr", "none");
			setDisplay("loid_tr", "none");
			setDisplay("CPU_rate_tr", "none");
			setDisplay("mem_rate_tr", "none");
			setDisplay("server_port_tr", "none");
			setDisplay("serial_number_tr", "none");
		}
		else
		{
			setDisplay("serial_number_tr", "");
		}
	}
	
	/*GLOBE /Thailand TRUE requires display of System UpTime(Source of demand:qiankai)*/
	else if(ispNameCode == 15 || ispNameCode == 22)	
		setDisplay("sysUpTime_tr", "");

	var pon_type_node = document.getElementById("device_descrip_value");
	var pon_type = 'GPON';
	pon_type_node.innerHTML = pon_type;

	if(ispNameCode == 4 || ispNameCode == 16)//3BB/viettel
		setDisplay("serial_number_tr", "");

	var DEV_TYPE = '';
//	if(DEV_TYPE == '01A9G' && ispNameCode == '4')	//3BB A9G
	if(ispNameCode == '4')	//3BB	//modify by wuxj, 20180720
	{
		setDisplay("flash_rate_tr", "");
	}
	
	var port_value = document.getElementById("server_port_value");
	var web_port = '80';
	port_value.innerHTML = web_port;
	
	var ONU_regstate = document.getElementById("ONU_regstate");
	var loid_state = '1';
	if(pon_type == "EPON")
	{
		var loid_state_epon = '';
		if(loid_state_epon == 1)
		{
			ONU_regstate.innerHTML = _("REG"); /*registered*/
		}
		else
		{
			ONU_regstate.innerHTML = _("NO_REG");/*no registered*/
		}
	}
	else
	{
		switch(parseInt(loid_state))
		{
			case 0:
			ONU_regstate.innerHTML = _("INIT");
			break;
			case 1:
			ONU_regstate.innerHTML = _("OK");
			break;
			case 2:
			ONU_regstate.innerHTML = _("LOID_ERR");
			break;
			case 3:
			ONU_regstate.innerHTML = _("LPWD_ERR");
			break;
			case 4:
			ONU_regstate.innerHTML = _("LOID_COLLISION");
			break;
			case 10:
			ONU_regstate.innerHTML = _("SN_COLLISION");
			break;
			case 11:
			ONU_regstate.innerHTML = _("NO_RESOURCE");
			break;
			case 12:
			ONU_regstate.innerHTML = _("TYPE_ERR");
			break;
			case 13:
			ONU_regstate.innerHTML = _("SN_ERR");
			break;
			case 14:
			ONU_regstate.innerHTML = _("PWD_ERR");
			break;
			case 15:
			ONU_regstate.innerHTML = _("PWD_COLLISION");
			break;
			default:
			ONU_regstate.innerHTML = _("INIT");
			break;
		}
	}

	var onustate_value = 'O5(STATE_OPERATION)';
	var onu_state_node = document.getElementById("onu_state_value");
	if((ispNameCode == 9 || ispNameCode == 54) && (curUserType == 1)) /*Romanian/MAGYAR_4IG general user*/
	{
		if(onustate_value == "O5(STATE_OPERATION)")
		{
			onu_state_node.innerHTML = "Online";
		}
		else
		{
			onu_state_node.innerHTML = "Offline";
		}
	}
	else
	{
		onu_state_node.innerHTML = 'O5(STATE_OPERATION)';
	}

	var catv_enable_value = '';
	var catv_enable_node = document.getElementById("catv_enable");
	if(catv_enable_value == 1)
	{
		catv_enable_node.innerHTML = _("Enable");
	}
	else
	{
		catv_enable_node.innerHTML = _("Disable");
	}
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
              <td id="deviceinf_prompt" class="title_01" style="padding-left: 10px;" width="100%"></td>
            </tr>
          </tbody>
        </table></td>
    </tr>
  </tbody>
</table>
<table border="0" cellpadding="0" cellspacing="0" width="100%">
  <tbody>
    <tr>
      <td height="5px"></td>
    </tr>
  </tbody>
</table>
<table class="tabal_bg" border="0" cellpadding="0" cellspacing="1" width="100%">
  <tbody>
    <tr class="tabal_head">
      <td colspan="2" id="DeInf">Device Information</td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="softver">Software Version</td>
      <td class="tabal_right">RP2951</td>
    </tr>
    <tr id = "hardver_tr">
      <td class="tabal_left" width="25%" id="hardver">Hardware Version</td>
      <td class="tabal_right">WKE2.094.278A01</td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="device_model">Device Model</td>
      <td class="tabal_right">HG6243C</td>
    </tr>
    <tr id = "device_descrip_tr">
      <td class="tabal_left" width="25%" id="device_descrip">Device Description</td>
      <td class="tabal_right" id="device_descrip_value"></td>
    </tr>
    <tr id ="serial_number_tr">
      <td class="tabal_left" width="25%" id="serial_number">Serial Number</td>
      <td class="tabal_right">FHTT0000TEST</td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="ONU_state">ONU State</td>
      <td class="tabal_right" id="onu_state_value"></td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="ONU_reg_title">ONU Regist State</td>
      <td class="tabal_right" id="ONU_regstate"></td>
    </tr>
    <tr id="pon_state_tr" style="display: none">
      <td class="tabal_left" width="25%" id="pon_reg_title">PON Authentication State</td>
      <td class="tabal_right"><script language="javascript">
					var codeTxt = codeTransform1();
					document.write(codeTxt);
				</script>
      </td>
    </tr>
    <tr id = "loid_tr">
      <td class="tabal_left" width="25%" >LOID</td>
      <td class="tabal_right" id="ONU_LOID">fiberhome</td>
    </tr>
    <tr id = "CPU_rate_tr">
      <td class="tabal_left" width="25%" id="CPU_rate">CPU Usage</td>
      <td class="tabal_right">37.80%</td>
    </tr>
    <tr id = "mem_rate_tr">
      <td class="tabal_left" width="25%" id="mem_rate">Memory Usage</td>
      <td class="tabal_right">45.42%</td>
    </tr>
    <tr id = "flash_rate_tr" style="display: none">
      <td class="tabal_left" width="25%" id="flash_rate">Flash Usage</td>
      <td class="tabal_right"></td>
    </tr>
    <tr id = "server_port_tr">
      <td class="tabal_left" width="25%" id="server_port">Web Server Port</td>
      <td class="tabal_right" id="server_port_value"></td>
    </tr>
    <tr id= "sysUpTime_tr" style="display: none">
      <td class="tabal_left" width="25%" id="upTimeTitle">System UpTime</td>
      <td class="tabal_right" id="upTime">8
        d
        4
        h
        2
        m
        53
        s</td>
    </tr>
  </tbody>
</table>
<table id="catv_rf" class="tabal_bg" border="0" cellpadding="0" cellspacing="1" width="100%">
  <tbody>
    <tr >
      <td class="tabal_left" width="25%" id="catv_enable_title">CATV State</td>
      <td class="tabal_right" id="catv_enable" ></td>
    </tr>
    <tr >
      <td class="tabal_left" width="25%" id="catv_revpower_title">CATV Received Power</td>
      <td class="tabal_right" >
        dBm</td>
    </tr>
    <tr >
      <td class="tabal_left" width="25%" id="rf_power_title">CATV RF Power</td>
      <td class="tabal_right"  >
        dBmV</td>
    </tr>
  </tbody>
</table>
</body>
</html>
