import React from 'react';
import { makeStyles } from '@material-ui/core';

const useStyles = makeStyles({
  k: {
    fontWeight: 900,
    fontSize: 28,
    color: '#7df3e1',
    fontFamily: '"Orbitron", "Roboto", sans-serif',
    letterSpacing: -2,
    border: '2px solid #7df3e1',
    padding: '0 4px',
    borderRadius: 4,
  },
});

const LogoIcon = () => {
  const classes = useStyles();

  return (
    <div className={classes.k}>K</div>
  );
};

export default LogoIcon;
