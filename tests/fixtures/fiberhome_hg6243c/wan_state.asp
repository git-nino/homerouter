<html>
<head>
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="-1">
<meta http-equiv="Refresh" content="20">
<meta charset="utf-8">
<link rel="stylesheet" href="../style/style.css" type="text/css"/>
<script type="text/javascript" src="/lang/b28n.js"></script>
<script type="text/javascript" src="/js/utils.js"></script>
<script type="text/javascript" src="/js/checkValue.js"></script>
<script type="text/javascript" src="/js/wan_state.js"></script>
<script type="text/javascript" src="../js/jquery.js"></script>
<title>WAN STATE</title>
<script language="JavaScript" type="text/javascript">

var  checkResult = '2'
web_access_check( checkResult) ;

var lang = '';
Butterlate.setTextDomain("state", lang);

var previousTR = null;

var ispName = '34';
var curUserType = '1';

var setWAN_IPV6InfoSync = '0';
//var setLanstateSync = '<--% setLanstateSync(); %>';
var get_wan_detail = '';

var wan_num = '1';
var wan_mac_buff = '02:00:00:00:00:01|';
var wan_gateway_bufftemp = '203axs@o0axs@o113axs@o1|';
var wan_gateway_buff = changeipAddress(wan_gateway_bufftemp);
var uptime_buff = '47208|';
var pppoe_state = '';

var V6_wan_num = '';

var WEB_COMM_WAN_CFG = '1';
var ip_stack_mode = '0';
var ip_stack_mode_arr = ip_stack_mode.split("|");

var wan_v6_ip_state = 'Down';
var wan_v6_ip_state_arr = wan_v6_ip_state.split("|");

var staticIp_ipv6 = '&#32;';
var staticIp_ipv6_arr = staticIp_ipv6.split("|");
var IPv6_Gateway = '&#32;';
var IPv6_Gateway_arr = IPv6_Gateway.split("|");
var IPv6_Pri_DNS = '&#32;';
var IPv6_Pri_DNS_arr = IPv6_Pri_DNS.split("|");
var IPv6_Sec_DNS = '&#32;';
var IPv6_Sec_DNS_arr = IPv6_Sec_DNS.split("|");
var IPv6_prefix = '/0';
var IPv6_prefix_arr = IPv6_prefix.split("|");

</script>
</head>
<body class="mainbody" onLoad="initValue()">
<table border="0" cellpadding="0" cellspacing="0" width="100%">
  <tbody>
    <tr>
      <td class="prompt"><table border="0" cellpadding="0" cellspacing="0" width="100%">
          <tbody>
            <tr>
              <td id="wan_statePrompt" style="padding-left: 10px;" class="title_01" width="100%"></td>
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
  <table id="tb_wanstate" class="tabal_bg" border="0" cellpadding="0" cellspacing="1" width="100%">
    <tbody>
      <tr class="tabal_head">
        <td colspan="5" id="wanListHead">WAN State</td>
      </tr>
      <tr class="tabal_title">
        <td width="8%" align="center" id="wan_name">Index</td>
        <td width="9%" align="center" id="wan_state">State</td>
        <td width="10%" align="center" id="wan_mode">Mode</td>
        <td width="9%" align="center" id="ip_mode">IP Type</td>
        <td width="14%" align="center" >IP</td>
        <td width="15%" align="center" id="wan_mask">Mask</td>
        <td width="14%" align="center" >DNS</td>
        <td width="7%" align="center" id="wan_vlan">VLAN/Priority</td>
        <td width="5%" align="center" id="wan_type">Connection Type</td>
      </tr>
      <tr id='record_0' class='tabal_01' onclick='selectLine(this.id);'>
<td id='wan_state_0' align='center'>1</td><td id='wan_state_0' align='center'>Up</td><td id='wan_mode_0' align='center'>INTERNET</td><td id='ip_mode_0' align='center'>PPPoE</td><td id='wan_ip_0' align='center'>203.0.113.10</td><td id='wan_mask_0' align='center'>255.255.255.255</td><td id='wan_V4dns_0' align='center'>198.51.100.1</td><td id='wan_vlan_0' align='center'>12/255</td><td id='wan_type_0' align='center'>Route</td></tr>

    </tbody>
  </table>
</div>
<table  border="0" cellpadding="0" cellspacing="1" width="100%">
  <tbody>
    <tr>
      <td height="5px"></td>
    </tr>
  </tbody>
</table>
<table id="wan_state_table" class="tabal_bg" cellpadding="0" cellspacing="1" width="100%" style="display: none;">
  <tbody>
    <tr class="tabal_head">
      <td colspan="5" >More Information</td>
    </tr>
    <tr id="tr_ppp_state" style="display: none;">
      <td class="tabal_left" width="25%">PPPoE State</td>
      <td class="tabal_right" id="ppp_stateDetail"></td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%">WAN Mac</td>
      <td class="tabal_right" id="wan_mac"></td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%">Connection Uptime</td>
      <td class="tabal_right" id="wan_uptime"></td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%">Gateway</td>
      <td class="tabal_right" id="wan_gateway"></td>
    </tr>
  </tbody>
</table>
<table  id="ipv6_wan_state" class="tabal_bg" border="0" cellpadding="0" cellspacing="1" width="100%">
  <tbody>
    <tr class="tabal_head">
      <td colspan="2" id="v6State">IPv6 State</td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="wan_ipv6_state_title">WAN IPv6 State</td>
      <td class="tabal_right" id="td_wan_ipv6_state"></td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="wanIpv6">IPv6 Address</td>
      <td class="tabal_right" id="td_ipv6_ip"></td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="wanprefix">Prefix</td>
      <td class="tabal_right" id="td_ipv6_prefix"></td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="gateway_v6">Default Gateway</td>
      <td class="tabal_right" id="td_ipv6_gw"></td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="wan_dns">Primary DNS Server</td>
      <td class="tabal_right" id="td_ipv6_pridns"></td>
    </tr>
    <tr>
      <td class="tabal_left" width="25%" id="wan_dns2">Secondary DNS Server</td>
      <td class="tabal_right" id="td_ipv6_secdns"></td>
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
<table  id="ipv6_mutiwan_state" class="tabal_bg" border="0" cellpadding="0" cellspacing="1" width="100%" style="display: none;">
  <tbody>
    <tr class="tabal_head">
      <td colspan="5" id="v6State_title">IPv6 State</td>
    </tr>
    <tr class="tabal_title">
      <td width="8%" align="center" id="v6_index_title">Index</td>
      <td width="9%" align="center" id="v6_state_title">State</td>
      <td width="20%" align="center" id="v6_IPMode_title">Mode</td>
      <td width="63%"colspan="2" align="center"  id="v6_address_title">IPv6 Address</td>
    </tr>
    
  <table  border="0" cellpadding="0" cellspacing="1" width="100%">
    <tbody>
      <tr>
        <td height="22"></td>
      </tr>
    </tbody>
  </table>
  </tbody>
</table>
</body>
</html>