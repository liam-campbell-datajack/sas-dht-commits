/****************************************************
 * Base data set (8AM - 5PM)
 ****************************************************/
	proc sql;
	create table base (INTERVAL	num format=time., SERVICE_LEVEL	num, QUEUE_TIME	num, SENTIMENT num);
		insert into base 
			values('8:00:00't,0.678709503625687,201.83232068192,24.240411507366)
			values('9:00:00't,0.796367958128867,170.123316735348,24.2794921139501)
			values('10:00:00't,0.68644464328102,203.903003501111,24.2735725367836)
			values('11:00:00't,0.704346584075627,203.650965532559,24.2616585784105)
			values('12:00:00't,0.577742469067347,355.990522078581,24.2201211345876)
			values('13:00:00't,0.612726919916478,319.838617595085,24.2100149022827)
			values('14:00:00't,0.653471303123074,269.386894606945,24.2027047287247)
			values('15:00:00't,0.565043114435476,321.335510032592,24.1897061607298)
			values('16:00:00't,0.492170090172067,316.37990556427,24.2274897298297)
			values('17:00:00't,0.360021011046207,498.029468901219,24.2062907930601)
	;run;

/****************************************************
 * Percentiles to be used in color coding
 ****************************************************/
	proc univariate data=base noprint;
	  var SERVICE_LEVEL;
		output out=SERVICE_PCNTILES pctlpre=SRV_P_ pctlpts= 1,10,20,30,40,50,60,70,80,90;
	run;

	proc univariate data=base noprint;
	  var QUEUE_TIME;
		output out=QUEUE_PCNTILES MEDIAN=MED MAX=MAX pctlpre=QUE_P_ pctlpts= 1,10,20,30,40,50,60,70,80,90;
	run;


	proc univariate data=base noprint;
	  var Sentiment;
		output out=Sentiment_PCNTILES pctlpre=SNT_P_ pctlpts= 10,20,30,40,50,60,70,80,90;
	run;

/****************************************************
 * Assign color coding colors based on percentile
 ****************************************************/
	proc sql;
	create table design_for_chart as
	Select 
	base.*,
	case when base.SERVICE_LEVEL <= SRV_PCT.SRV_P_10 then '#cb181d' /*Dark Red*/
		 when SRV_PCT.SRV_P_10 < base.SERVICE_LEVEL <= SRV_P_20 then '#de2d26' /*Red*/
		 when SRV_PCT.SRV_P_20 < base.SERVICE_LEVEL <= SRV_P_30 then '#fcae91' /*Light Red*/
		 when SRV_PCT.SRV_P_30 < base.SERVICE_LEVEL <= SRV_P_40 then '#fcbba1' /*Pink*/
		 when SRV_PCT.SRV_P_40 < base.SERVICE_LEVEL <= SRV_P_50 then '#fff5f0' /*Light Pink*/
		 when SRV_PCT.SRV_P_50 < base.SERVICE_LEVEL <= SRV_P_60 then '#f7fcf5' /*Extreme Light Green*/
		 when SRV_PCT.SRV_P_60 < base.SERVICE_LEVEL <= SRV_P_70 then '#c7e9c0' /*Very Light Green*/
		 when SRV_PCT.SRV_P_70 < base.SERVICE_LEVEL <= SRV_P_80 then '#bae4b3' /*Light Green*/
		 when SRV_PCT.SRV_P_80 < base.SERVICE_LEVEL <= SRV_P_90 then '#74c476' /*Green*/
		 when SRV_PCT.SRV_P_90 < base.SERVICE_LEVEL then '#238b45' /*Dark Green*/
	end as SRV_COLOR,

	case when base.QUEUE_TIME <= QUE_PCT.QUE_P_10 then '#238b45' /*Dark Green*/
		 when QUE_PCT.QUE_P_10 < base.QUEUE_TIME <= QUE_P_20 then '#74c476' /*Green*/
		 when QUE_PCT.QUE_P_20 < base.QUEUE_TIME <= QUE_P_30 then '#bae4b3' /*Light Green*/
		 when QUE_PCT.QUE_P_30 < base.QUEUE_TIME <= QUE_P_40 then '#c7e9c0' /*Very Light Green*/
		 when QUE_PCT.QUE_P_40 < base.QUEUE_TIME <= QUE_P_50 then '#f7fcf5' /*Extreme Light Green*/
		 when QUE_PCT.QUE_P_50 < base.QUEUE_TIME <= QUE_P_60 then '#fff5f0' /*Light Pink*/
		 when QUE_PCT.QUE_P_60 < base.QUEUE_TIME <= QUE_P_70 then '#fcbba1' /*Pink*/
		 when QUE_PCT.QUE_P_70 < base.QUEUE_TIME <= QUE_P_80 then '#fcae91' /*Light Red*/
		 when QUE_PCT.QUE_P_80 < base.QUEUE_TIME <= QUE_P_90 then '#de2d26' /*Red*/
		 when QUE_PCT.QUE_P_90 < base.QUEUE_TIME then '#cb181d' /*Dark Red*/
	end as QUE_COLOR,

	case when base.Sentiment <= SNT_PCT.SNT_P_10 then '#cb181d' /*Dark Red*/
		 when SNT_PCT.SNT_P_10 < base.Sentiment <= SNT_P_20 then '#de2d26' /*Red*/
		 when SNT_PCT.SNT_P_20 < base.Sentiment <= SNT_P_30 then '#fcae91' /*Light Red*/
		 when SNT_PCT.SNT_P_30 < base.Sentiment <= SNT_P_40 then '#fcbba1' /*Pink*/
		 when SNT_PCT.SNT_P_40 < base.Sentiment <= SNT_P_50 then '#fff5f0' /*Light Pink*/
		 when SNT_PCT.SNT_P_50 < base.Sentiment <= SNT_P_60 then '#f7fcf5' /*Extreme Light Green*/
		 when SNT_PCT.SNT_P_60 < base.Sentiment <= SNT_P_70 then '#c7e9c0' /*Very Light Green*/
		 when SNT_PCT.SNT_P_70 < base.Sentiment <= SNT_P_80 then '#bae4b3' /*Light Green*/
		 when SNT_PCT.SNT_P_80 < base.Sentiment <= SNT_P_90 then '#74c476' /*Green*/
		 when SNT_PCT.SNT_P_90 < base.Sentiment then '#238b45' /*Dark Green*/
	end as SNT_COLOR

	from base,
			SERVICE_PCNTILES SRV_PCT,
			Sentiment_PCNTILES SNT_PCT,
			QUEUE_PCNTILES QUE_PCT
	;run;


/****************************************************
 * Keep only working hours
 ****************************************************/
	data WORKDAY;
	set design_for_chart;
	if hms(8,0,0) <= INTERVAL <= HMS(17,0,0);
