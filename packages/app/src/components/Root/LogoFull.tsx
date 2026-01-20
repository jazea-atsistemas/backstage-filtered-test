import { makeStyles } from '@material-ui/core';

const useStyles = makeStyles({
  container: {
    display: 'flex',
    alignItems: 'center',
    height: 30,
    whiteSpace: 'nowrap',
    overflow: 'hidden',
  },
  k: {
    fontWeight: 900,
    fontSize: 24,
    color: '#7df3e1',
    marginRight: 4,
    fontFamily: '"Orbitron", "Roboto", sans-serif',
    letterSpacing: -1,
  },
  text: {
    fontWeight: 700,
    fontSize: 18,
    color: '#fff',
    fontFamily: '"Rajdhani", "Roboto", sans-serif',
    letterSpacing: 0.5,
  },
  backstage: {
    fontWeight: 300,
    fontSize: 14,
    color: 'rgba(255, 255, 255, 0.5)',
    marginLeft: 6,
    borderLeft: '1px solid rgba(255, 255, 255, 0.3)',
    paddingLeft: 8,
    fontFamily: '"Roboto", sans-serif',
  },
});

const LogoFull = () => {
  const classes = useStyles();

  return (
    <div className={classes.container}>
      <span className={classes.k}>K</span>
      <span className={classes.text}>knowmadmood</span>
      <span className={classes.backstage}>Backstage</span>
    </div>
  );
};

export default LogoFull;
