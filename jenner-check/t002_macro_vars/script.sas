/*************************************************
##################################################
*************************************************/;

%macro vars(dset);
  proc sql noprint;
    select name
      into :vars separated by " "
        from dictionary.columns
          where libname = "WORK" & memname = "%upcase(&dset.)";
  quit;
%mend;

/************************************************/;

%macro case(dset, case);
  %local list;

  proc sql noprint;
    select cats(name, "=", &case.(name))
      into :list separated by " "
        from dictionary.columns
          where libname = "WORK" & memname = "%upcase(&dset.)";
  quit;
  
  proc datasets library = work nolist;
    modify &dset.;
    rename &list.;
  quit;
%mend;

/************************************************/;

%macro excl(vars, list);
  %sysfunc(prxchange(s/\b%sysfunc(tranwrd(&list.,%str( ),%str(\b|\b)))\b//,-1,&vars.));
%mend;

/*************************************************
##################################################
*************************************************/;
/* caller: exercise the vars/case/excl macros on a small table */
%global vars;

data work.demo;
  input id Alpha $ Beta $ Gamma;
  datalines;
1 a x 10
2 b y 20
3 c z 30
;
run;

%vars(demo);
%put vars=&vars.;

%case(demo, lowcase);
%vars(demo);
%put after_case=&vars.;

%put excl=%excl(id alpha beta gamma, alpha gamma);
